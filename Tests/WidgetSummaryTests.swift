import Testing
@testable import CrownLock

struct WidgetSummaryTests {
    private func progress(levels: Int, dailies: [Int]) -> GameProgress {
        var progress = GameProgress()
        if levels > 0 {
            for level in 1...levels {
                progress.record(CrackRecord(level: level, seconds: 30, strikes: 0, date: .now))
            }
        }
        for value in dailies {
            progress.recordDaily(DailyRecord(day: DayKey(value: value), tier: .forLevel(1), seconds: 30, strikes: 0))
        }
        return progress
    }

    @Test func freshPlayer() {
        let summary = WidgetSummary(progress: GameProgress(), today: DayKey(value: 2026_12_07))
        #expect(summary.level == 1)
        #expect(summary.tier.name == "Tin")
        #expect(summary.dailyLine == "Daily lock ready")
        #expect(summary.nextAchievement.title == "First Crack")
    }

    @Test func dailyDoneWithAStreak() {
        let summary = WidgetSummary(progress: progress(levels: 12, dailies: [2026_12_06, 2026_12_07]),
                                    today: DayKey(value: 2026_12_07))
        #expect(summary.level == 13)
        #expect(summary.tier.name == "Lead")
        #expect(summary.dailyLine == "Daily done · 2 days")
        #expect(!summary.streakAtRisk)
    }

    @Test func streakWaitingOnToday() {
        let summary = WidgetSummary(progress: progress(levels: 0, dailies: [2026_12_05, 2026_12_06]),
                                    today: DayKey(value: 2026_12_07))
        #expect(summary.streakAtRisk)
        #expect(summary.dailyLine == "Daily open · 2-day streak")
    }
}
