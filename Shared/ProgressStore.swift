import Foundation
import Observation
import WatchConnectivity

/// Owns progress and settings.
///
/// - Always saved on the device (UserDefaults).
/// - Synced with the paired device through WatchConnectivity's application
///   context (latest state, merged on arrival).
/// - On iPhone, also saved to iCloud key-value storage when the player picks
///   iCloud, so progress survives a reinstall or a new phone.
@MainActor
@Observable
final class ProgressStore: NSObject {
    static let shared = ProgressStore()

    private(set) var progress: GameProgress
    private(set) var settings: AppSettings
    private(set) var isPaired = false

    @ObservationIgnored private var reminderTask: Task<Void, Never>?
    #if os(iOS)
    @ObservationIgnored private var cloudObserver: (any NSObjectProtocol)?
    #endif

    // v3: 100 tiers. Saves under an older key are reset once on upgrade
    // (see `loadProgress`), so everyone starts again from level 1.
    nonisolated private static let progressKey = "progress.v3"
    nonisolated private static let legacyProgressKeys = ["progress.v1", "progress.v2"]
    nonisolated private static let settingsKey = "settings.v1"
    nonisolated private static let progressContextKey = "progress"
    nonisolated private static let settingsContextKey = "settings"

    override init() {
        progress = Self.loadProgress()
        settings = Self.load(AppSettings.self, key: Self.settingsKey) ?? AppSettings()
        super.init()

        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
        #if os(iOS)
        startCloud()
        #endif
        updateReminders()
    }

    // MARK: - Progress

    func record(_ record: CrackRecord) {
        progress.record(record)
        progressChanged()
    }

    func recordDaily(_ record: DailyRecord) {
        progress.recordDaily(record)
        progressChanged()
    }

    func reset() {
        progress = GameProgress(epoch: .now)
        progressChanged()
    }

    // MARK: - Settings

    func updateSettings(_ change: (inout AppSettings) -> Void) {
        var new = settings
        change(&new)
        guard new != settings else { return }
        new.updatedAt = .now
        adoptSettings(new)
        push()
    }

    /// Call when the app becomes active: the day may have rolled over.
    func refresh() {
        #if os(iOS)
        pullFromCloud()
        #endif
        updateReminders()
    }

    // MARK: - Private

    private func progressChanged() {
        saveProgress()
        push()
        updateReminders()
    }

    private func apply(_ remote: GameProgress) {
        let merged = progress.merged(with: remote)
        guard merged != progress else { return }
        progress = merged
        // Pass the merge on, so whichever side was behind catches up.
        progressChanged()
    }

    private func apply(_ remote: AppSettings) {
        guard remote.updatedAt > settings.updatedAt else { return }
        adoptSettings(remote)
    }

    private func adoptSettings(_ new: AppSettings) {
        #if os(iOS)
        let switchedToCloud = new.storage == .iCloud && settings.storage != .iCloud
        #endif
        settings = new
        Self.save(settings, key: Self.settingsKey)
        #if os(iOS)
        if switchedToCloud {
            pullFromCloud()
            pushToCloud()
        }
        #endif
        updateReminders()
    }

    private func saveProgress() {
        Self.save(progress, key: Self.progressKey)
        #if os(iOS)
        pushToCloud()
        #endif
    }

    /// Rebuilds reminders. Each run waits for the previous one, so a quick
    /// series of changes can't interleave removing and adding requests.
    private func updateReminders() {
        let settings = settings
        let progress = progress
        let previous = reminderTask
        reminderTask = Task {
            await previous?.value
            await ReminderScheduler.reschedule(settings: settings, progress: progress)
        }
    }

    // MARK: - Watch sync

    private func push() {
        let session = WCSession.default
        guard WCSession.isSupported(), session.activationState == .activated,
              let progressData = try? JSONEncoder().encode(progress),
              let settingsData = try? JSONEncoder().encode(settings) else { return }
        #if os(iOS)
        guard session.isPaired, session.isWatchAppInstalled else { return }
        #endif
        try? session.updateApplicationContext([
            Self.progressContextKey: progressData,
            Self.settingsContextKey: settingsData,
        ])
    }

    private func received(progress remoteProgress: GameProgress?, settings remoteSettings: AppSettings?) {
        if let remoteSettings { apply(remoteSettings) }
        if let remoteProgress { apply(remoteProgress) }
    }

    private func sessionActivated(paired: Bool, progress: GameProgress?, settings: AppSettings?) {
        isPaired = paired
        received(progress: progress, settings: settings)
        push()
    }

    // MARK: - Storage helpers

    /// The saved progress. A save from an older version is replaced by a
    /// reset stamped now, which beats the old data on the other device and
    /// in iCloud. With no save at all (a fresh install) progress starts
    /// empty and undated, so it merges with whatever the other device has.
    private static func loadProgress() -> GameProgress {
        if let saved = load(GameProgress.self, key: progressKey) { return saved }
        let defaults = UserDefaults.standard
        guard legacyProgressKeys.contains(where: { defaults.data(forKey: $0) != nil }) else {
            return GameProgress()
        }
        let reset = GameProgress(epoch: .now)
        save(reset, key: progressKey)
        legacyProgressKeys.forEach(defaults.removeObject(forKey:))
        return reset
    }

    private static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private static func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    nonisolated private static func decode<T: Decodable>(_ type: T.Type, from context: [String: Any], key: String) -> T? {
        guard let data = context[key] as? Data else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}

// MARK: - iCloud (iPhone)

#if os(iOS)
extension ProgressStore {
    /// Whether this build carries the iCloud entitlement (ICLOUD flag; it
    /// needs a paid developer team). Without it everything stays on device.
    nonisolated static var iCloudBuildEnabled: Bool {
        #if ICLOUD
        true
        #else
        false
        #endif
    }

    /// Whether the device is signed in to iCloud.
    var isICloudAvailable: Bool { FileManager.default.ubiquityIdentityToken != nil }

    private var cloud: NSUbiquitousKeyValueStore { .default }

    private var usesCloud: Bool { Self.iCloudBuildEnabled && settings.storage == .iCloud }

    fileprivate func startCloud() {
        guard Self.iCloudBuildEnabled else { return }
        cloudObserver = NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: NSUbiquitousKeyValueStore.default,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.pullFromCloud() }
        }
        cloud.synchronize()
        pullFromCloud()
    }

    fileprivate func pullFromCloud() {
        guard usesCloud,
              let data = cloud.data(forKey: Self.cloudKey),
              let remote = try? JSONDecoder().decode(GameProgress.self, from: data) else { return }
        apply(remote)
    }

    fileprivate func pushToCloud() {
        guard usesCloud,
              let data = try? JSONEncoder().encode(progress) else { return }
        cloud.set(data, forKey: Self.cloudKey)
    }

    nonisolated fileprivate static var cloudKey: String { "progress.v3" }
}
#endif

// MARK: - WCSessionDelegate

extension ProgressStore: WCSessionDelegate {
    nonisolated func session(_ session: WCSession,
                             activationDidCompleteWith state: WCSessionActivationState,
                             error: Error?) {
        guard state == .activated else { return }
        let context = session.receivedApplicationContext
        let progress = Self.decode(GameProgress.self, from: context, key: Self.progressContextKey)
        let settings = Self.decode(AppSettings.self, from: context, key: Self.settingsContextKey)
        #if os(iOS)
        let paired = session.isPaired
        #else
        let paired = true
        #endif
        Task { @MainActor in
            self.sessionActivated(paired: paired, progress: progress, settings: settings)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) {
        let progress = Self.decode(GameProgress.self, from: context, key: Self.progressContextKey)
        let settings = Self.decode(AppSettings.self, from: context, key: Self.settingsContextKey)
        Task { @MainActor in self.received(progress: progress, settings: settings) }
    }

    #if os(iOS)
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        // Happens when the user switches watches; reconnect to the new one.
        WCSession.default.activate()
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        let paired = session.isPaired
        Task { @MainActor in
            self.isPaired = paired
            self.push()
        }
    }
    #endif
}
