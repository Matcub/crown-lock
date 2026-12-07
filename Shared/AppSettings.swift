import Foundation

/// Preferences shared by the iPhone and watch. The newest change wins.
struct AppSettings: Codable, Equatable, Sendable {
    enum Storage: String, Codable, CaseIterable, Sendable {
        /// Saved on the device and backed up to iCloud (key-value storage).
        case iCloud
        /// Saved only on this device (still synced with the paired watch).
        case device

        var label: String {
            switch self {
            case .iCloud: "iCloud"
            case .device: "This device only"
            }
        }
    }

    var remindersEnabled = false
    var reminderHour = 19
    var reminderMinute = 0
    var storage: Storage = .iCloud
    /// Sound effects on the watch, on top of the haptics.
    var soundEnabled = false
    /// A late reminder on days a streak would otherwise end.
    var streakNudgeEnabled = true
    var updatedAt: Date = .distantPast

    init() {}

    // Decoded by hand so settings saved by older versions still load.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let defaults = AppSettings()
        remindersEnabled = try container.decodeIfPresent(Bool.self, forKey: .remindersEnabled)
            ?? defaults.remindersEnabled
        reminderHour = try container.decodeIfPresent(Int.self, forKey: .reminderHour) ?? defaults.reminderHour
        reminderMinute = try container.decodeIfPresent(Int.self, forKey: .reminderMinute) ?? defaults.reminderMinute
        storage = try container.decodeIfPresent(Storage.self, forKey: .storage) ?? defaults.storage
        soundEnabled = try container.decodeIfPresent(Bool.self, forKey: .soundEnabled) ?? defaults.soundEnabled
        streakNudgeEnabled = try container.decodeIfPresent(Bool.self, forKey: .streakNudgeEnabled)
            ?? defaults.streakNudgeEnabled
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? defaults.updatedAt
    }
}
