import Foundation
import WatchConnectivity

// Keeps the watch and iPhone in step through WatchConnectivity's application
// context: each side sends its latest state and merges what arrives.
extension ProgressStore {
    nonisolated private static let progressContextKey = "progress"
    nonisolated private static let settingsContextKey = "settings"

    /// Sends the latest progress and settings to the other device.
    func push() {
        let session = WCSession.default
        guard WCSession.isSupported(), session.activationState == .activated,
              let progressData = try? JSONEncoder().encode(progress),
              let settingsData = try? JSONEncoder().encode(settings) else { return }
        #if os(iOS)
        guard session.isPaired, session.isWatchAppInstalled else { return }
        #endif
        try? session.updateApplicationContext([
            Self.progressContextKey: progressData,
            Self.settingsContextKey: settingsData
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

    nonisolated private static func decode<T: Decodable>(
        _ type: T.Type, from context: [String: Any], key: String
    ) -> T? {
        guard let data = context[key] as? Data else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}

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
