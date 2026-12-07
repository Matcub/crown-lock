import Foundation

/// Whether this watch has finished the tutorial. Kept on the watch only:
/// it's about learning the feel of the Crown, not about progress.
enum TutorialState {
    static let doneKey = "tutorial.done"
    static let offeredKey = "tutorial.offered"

    static var isDone: Bool { UserDefaults.standard.bool(forKey: doneKey) }

    static func markDone() {
        UserDefaults.standard.set(true, forKey: doneKey)
    }
}
