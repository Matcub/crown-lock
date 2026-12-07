import Testing
@testable import CrownLock

struct DailyShareTests {
    private func record(seconds: Double = 83, strikes: Int = 0) -> DailyRecord {
        DailyRecord(day: DayKey(value: 2026_12_07), tier: .forLevel(151), seconds: seconds, strikes: strikes)
    }

    @Test func flawlessRunWithAStreak() {
        let lines = DailyShare.text(for: record(), streak: 5).split(separator: "\n").map(String.init)
        #expect(lines.count == 3)
        #expect(lines[0].hasPrefix("Crown Lock daily · "))
        #expect(lines[1] == "🔓 Silver lock cracked in 1:23 · flawless")
        #expect(lines[2] == "🔥 5-day streak")
    }

    @Test func strikesAndNoStreakLine() {
        let text = DailyShare.text(for: record(strikes: 2), streak: 1)
        #expect(text.contains("· 2 strikes"))
        #expect(!text.contains("streak"))
    }
}
