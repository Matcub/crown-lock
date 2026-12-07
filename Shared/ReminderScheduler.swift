import Foundation
import UserNotifications

/// Schedules what `ReminderPlan` asks for. Rebuilt whenever progress or
/// settings change.
///
/// Both the iPhone and the watch schedule with the same identifiers, so the
/// watch shows one reminder even when the iPhone forwards its own.
enum ReminderScheduler {
    static func isAuthorized() async -> Bool {
        let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        return status == .authorized || status == .provisional
    }

    /// Asks for permission if it hasn't been asked yet. Returns whether reminders can be shown.
    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        if await center.notificationSettings().authorizationStatus == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .sound])
        }
        return await isAuthorized()
    }

    static func reschedule(settings: AppSettings, progress: GameProgress) async {
        let center = UNUserNotificationCenter.current()
        let ours = await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter { $0.hasPrefix(ReminderPlan.dailyPrefix) || $0.hasPrefix(ReminderPlan.nudgePrefix) }
        center.removePendingNotificationRequests(withIdentifiers: ours)

        guard settings.remindersEnabled, await requestAuthorization() else { return }

        for reminder in ReminderPlan.reminders(settings: settings, progress: progress) {
            let content = UNMutableNotificationContent()
            content.title = reminder.title
            content.body = reminder.body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: reminder.when, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: reminder.id, content: content, trigger: trigger))
        }
    }
}
