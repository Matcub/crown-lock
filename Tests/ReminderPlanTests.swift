import Foundation
import Testing
@testable import CrownLock

struct ReminderPlanTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func date(_ day: Int, hour: Int) -> Date {
        let key = DayKey(value: day)
        return calendar.date(from: DateComponents(year: key.year, month: key.month, day: key.day, hour: hour))!
    }

    private func settings(hour: Int = 19, nudge: Bool = true) -> AppSettings {
        var settings = AppSettings()
        settings.remindersEnabled = true
        settings.reminderHour = hour
        settings.streakNudgeEnabled = nudge
        return settings
    }

    private func progress(dailies: [Int]) -> GameProgress {
        var progress = GameProgress()
        for value in dailies {
            progress.recordDaily(DailyRecord(day: DayKey(value: value), tier: .forLevel(1), seconds: 30, strikes: 0))
        }
        return progress
    }

    @Test func nothingWhenRemindersAreOff() {
        #expect(ReminderPlan.reminders(settings: AppSettings(), progress: GameProgress()).isEmpty)
    }

    @Test func aWeekOfDailyRemindersWithoutAStreak() {
        let plan = ReminderPlan.reminders(settings: settings(), progress: GameProgress(),
                                          now: date(2026_12_07, hour: 9), calendar: calendar)
        #expect(plan.count == 7)
        #expect(plan.allSatisfy { $0.id.hasPrefix(ReminderPlan.dailyPrefix) })
        #expect(plan.first?.when.hour == 19)
    }

    @Test func nudgesTodayAndTomorrowWhileAStreakIsAlive() {
        let streak = progress(dailies: [2026_12_05, 2026_12_06])
        let plan = ReminderPlan.reminders(settings: settings(), progress: streak,
                                          now: date(2026_12_07, hour: 9), calendar: calendar)
        let nudges = plan.filter { $0.id.hasPrefix(ReminderPlan.nudgePrefix) }
        #expect(nudges.map(\.id) == ["streak-nudge-20261207", "streak-nudge-20261208"])
        #expect(nudges.first?.when.hour == 21)
        #expect(nudges.first?.when.minute == 30)
        #expect(nudges.first?.title == "Your 2-day streak ends tonight")
    }

    @Test func noNudgeOnceTodayIsCracked() {
        let streak = progress(dailies: [2026_12_06, 2026_12_07])
        let plan = ReminderPlan.reminders(settings: settings(), progress: streak,
                                          now: date(2026_12_07, hour: 9), calendar: calendar)
        #expect(!plan.contains { $0.id == "streak-nudge-20261207" || $0.id == "daily-lock-20261207" })
        #expect(plan.contains { $0.id == "streak-nudge-20261208" })
    }

    @Test func nudgeCanBeSwitchedOff() {
        let streak = progress(dailies: [2026_12_06])
        let plan = ReminderPlan.reminders(settings: settings(nudge: false), progress: streak,
                                          now: date(2026_12_07, hour: 9), calendar: calendar)
        #expect(!plan.contains { $0.id.hasPrefix(ReminderPlan.nudgePrefix) })
    }

    @Test func nudgeStaysInTheEveningWindow() {
        let streak = progress(dailies: [2026_12_06])
        let morning = ReminderPlan.reminders(settings: settings(hour: 8), progress: streak,
                                             now: date(2026_12_07, hour: 7), calendar: calendar)
        #expect(morning.first { $0.id.hasPrefix(ReminderPlan.nudgePrefix) }?.when.hour == 20)
        // A reminder after the window gets no nudge.
        let late = ReminderPlan.reminders(settings: settings(hour: 23), progress: streak,
                                          now: date(2026_12_07, hour: 7), calendar: calendar)
        #expect(!late.contains { $0.id.hasPrefix(ReminderPlan.nudgePrefix) })
    }

    @Test func pastTimesAreSkipped() {
        let plan = ReminderPlan.reminders(settings: settings(), progress: GameProgress(),
                                          now: date(2026_12_07, hour: 20), calendar: calendar)
        #expect(plan.first?.id == "daily-lock-20261208")
    }
}
