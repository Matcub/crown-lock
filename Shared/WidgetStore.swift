import Foundation
import WidgetKit

/// A copy of the progress in the App Group, for the widget and the watch
/// complication, which can't read the app's own storage.
enum WidgetStore {
    static let appGroup = "group.com.mateypetkov.crownlock"
    private static let progressKey = "widget.progress"

    private static var defaults: UserDefaults? { UserDefaults(suiteName: appGroup) }

    /// Saves the copy and asks widgets to redraw.
    static func save(_ progress: GameProgress) {
        guard let defaults, let data = try? JSONEncoder().encode(progress) else { return }
        defaults.set(data, forKey: progressKey)
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func load() -> GameProgress? {
        guard let data = defaults?.data(forKey: progressKey) else { return nil }
        return try? JSONDecoder().decode(GameProgress.self, from: data)
    }
}
