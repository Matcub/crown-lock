import Foundation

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

    func startCloud() {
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

    func pullFromCloud() {
        guard usesCloud,
              let data = cloud.data(forKey: Self.cloudKey),
              let remote = try? JSONDecoder().decode(GameProgress.self, from: data) else { return }
        apply(remote)
    }

    func pushToCloud() {
        guard usesCloud,
              let data = try? JSONEncoder().encode(progress) else { return }
        cloud.set(data, forKey: Self.cloudKey)
    }

    nonisolated private static var cloudKey: String { "progress.v3" }
}
#endif
