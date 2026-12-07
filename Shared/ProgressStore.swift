import Foundation
import Observation
import WatchConnectivity

/// Owns progress and settings.
///
/// Watch sync lives in `ProgressStore+WatchSync.swift` and iCloud in
/// `ProgressStore+Cloud.swift`.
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
    /// Achievements that just arrived from the other device. The iPhone
    /// shows them and sets this back to nil.
    var pendingCelebration: CelebrationBatch?
    /// Whether a paired device is there to sync with. Set by watch sync.
    var isPaired = false

    @ObservationIgnored private var reminderTask: Task<Void, Never>?
    #if os(iOS)
    @ObservationIgnored var cloudObserver: (any NSObjectProtocol)?
    #endif

    // v3: 100 tiers. Saves under an older key are reset once on upgrade
    // (see `loadProgress`), so everyone starts again from level 1.
    nonisolated private static let progressKey = "progress.v3"
    nonisolated private static let legacyProgressKeys = ["progress.v1", "progress.v2"]
    nonisolated private static let settingsKey = "settings.v1"

    override init() {
        progress = Self.loadProgress()
        settings = Self.load(AppSettings.self, key: Self.settingsKey) ?? AppSettings()
        super.init()
        WidgetStore.save(progress)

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

    // MARK: - Changes

    private func progressChanged() {
        saveProgress()
        push()
        updateReminders()
    }

    /// Merges progress from the other device or iCloud.
    func apply(_ remote: GameProgress) {
        let merged = progress.merged(with: remote)
        guard merged != progress else { return }
        #if os(iOS)
        // Only the watch plays, so anything new here was earned there.
        let before = Set(progress.earnedAchievements.map(\.id))
        let fresh = merged.earnedAchievements.filter { !before.contains($0.id) }
        if !fresh.isEmpty {
            let waiting = pendingCelebration?.achievements ?? []
            pendingCelebration = CelebrationBatch(achievements: waiting + fresh)
        }
        #endif
        progress = merged
        // Pass the merge on, so whichever side was behind catches up.
        progressChanged()
    }

    /// Adopts settings from the other device if they're newer.
    func apply(_ remote: AppSettings) {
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
        WidgetStore.save(progress)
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

}
