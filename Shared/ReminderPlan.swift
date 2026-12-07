import Foundation

/// One notification to schedule.
struct PlannedReminder: Equatable, Sendable {
    let id: String
    let when: DateComponents
    let title: String
    let body: String
}

/// Decides which reminders to schedule. Kept apart from UserNotifications
/// so the rules can be tested.
///
/// - A daily reminder at the chosen time for the next week, skipping days
///   already cracked.
/// - A streak nudge later the same evening, only on today and tomorrow and
///   only while a streak would otherwise end that day.
enum ReminderPlan {
    static let dailyPrefix = "daily-lock-"
    static let nudgePrefix = "streak-nudge-"
    static let daysAhead = 7
    /// How long after the daily reminder the nudge comes, and the window it
    /// has to fall in.
    static let nudgeDelayMinutes = 150
    static let earliestNudgeMinute = 20 * 60
    static let latestNudgeMinute = 22 * 60 + 30

    static func reminders(settings: AppSettings, progress: GameProgress,
                          now: Date = .now, calendar: Calendar = .current) -> [PlannedReminder] {
        guard settings.remindersEnabled else { return [] }
        let today = DayKey(date: now, calendar: calendar)
        let tier = LockRules.forLevel(progress.nextLevel).tier
        var planned: [PlannedReminder] = []

        for offset in 0..<daysAhead {
            guard let day = today.adding(days: offset, calendar: calendar),
                  progress.daily(for: day) == nil else { continue }
            let streak = progress.dailyStreak(today: day)

            let reminderMinute = settings.reminderHour * 60 + settings.reminderMinute
            planned.append(PlannedReminder(
                id: dailyPrefix + String(day.value),
                when: components(day, minute: reminderMinute),
                title: "Your daily lock is ready",
                body: offset == 0 && streak > 0
                    ? "Crack today's \(tier.name) lock to keep your \(streak)-day streak."
                    : "A new \(tier.name) lock is waiting on your wrist."
            ))

            let nudgeMinute = min(max(reminderMinute + nudgeDelayMinutes, earliestNudgeMinute), latestNudgeMinute)
            if settings.streakNudgeEnabled, offset <= 1, streak > 0, nudgeMinute > reminderMinute {
                planned.append(PlannedReminder(
                    id: nudgePrefix + String(day.value),
                    when: components(day, minute: nudgeMinute),
                    title: "Your \(streak)-day streak ends tonight",
                    body: "Crack the \(tier.name) daily before midnight to keep it going."
                ))
            }
        }
        return planned.filter { reminder in
            guard let date = calendar.date(from: reminder.when) else { return false }
            return date > now
        }
    }

    private static func components(_ day: DayKey, minute: Int) -> DateComponents {
        DateComponents(year: day.year, month: day.month, day: day.day, hour: minute / 60, minute: minute % 60)
    }
}
