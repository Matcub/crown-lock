import Foundation
import UserNotifications

/// Schedules one reminder per day for the next week, skipping days whose
/// daily lock is already cracked. Rebuilt whenever progress or settings change.
///
/// Both the iPhone and the watch schedule with the same identifiers, so the
/// watch shows one reminder even when the iPhone forwards its own.
enum ReminderScheduler {
    private static let prefix = "daily-lock-"
    private static let daysAhead = 7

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
            .filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: ours)

        guard settings.remindersEnabled, await requestAuthorization() else { return }

        let calendar = Calendar.current
        let today = DayKey.today()
        let streak = progress.dailyStreak(today: today)
        let tier = LockRules.forLevel(progress.nextLevel).tier

        for offset in 0..<daysAhead {
            guard let day = today.adding(days: offset),
                  progress.daily(for: day) == nil else { continue }

            var when = DateComponents()
            when.year = day.year
            when.month = day.month
            when.day = day.day
            when.hour = settings.reminderHour
            when.minute = settings.reminderMinute
            guard let fireDate = calendar.date(from: when), fireDate > .now else { continue }

            let content = UNMutableNotificationContent()
            content.title = "Your daily lock is ready"
            if offset == 0 && streak > 0 {
                content.body = "Crack today's \(tier.name) lock to keep your \(streak)-day streak."
            } else {
                content.body = "A new \(tier.name) lock is waiting on your wrist."
            }
            content.sound = .default

            let request = UNNotificationRequest(
                identifier: prefix + String(day.value),
                content: content,
                trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)
            )
            try? await center.add(request)
        }
    }
}
