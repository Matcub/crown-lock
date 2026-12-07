import Foundation
import Testing
@testable import CrownLock

struct GameProgressTests {
    private func crack(_ level: Int, seconds: Double = 30) -> CrackRecord {
        CrackRecord(level: level, seconds: seconds, strikes: 0, date: .now)
    }

    private func daily(_ value: Int) -> DailyRecord {
        DailyRecord(day: DayKey(value: value), tier: .forLevel(1), seconds: 40, strikes: 0)
    }

    @Test func nextLevelFollowsHighestCracked() {
        var progress = GameProgress()
        #expect(progress.nextLevel == 1)
        for level in 1...12 { progress.record(crack(level)) }
        #expect(progress.nextLevel == 13)
        #expect(progress.crackedCount == 12)
    }

    @Test func keepsTheFasterRun() {
        var progress = GameProgress()
        progress.record(crack(1, seconds: 50))
        progress.record(crack(1, seconds: 70))
        #expect(progress.records[1]?.seconds == 50)
        progress.record(crack(1, seconds: 20))
        #expect(progress.records[1]?.seconds == 20)
    }

    @Test func sameEpochMergesBothSides() {
        let epoch = Date(timeIntervalSince1970: 1_000)
        var watch = GameProgress(epoch: epoch)
        var phone = GameProgress(epoch: epoch)
        watch.record(crack(1, seconds: 40))
        watch.record(crack(2))
        phone.record(crack(1, seconds: 25))
        let merged = watch.merged(with: phone)
        #expect(merged.crackedCount == 2)
        #expect(merged.records[1]?.seconds == 25)
        #expect(merged == phone.merged(with: watch))
    }

    @Test func newerEpochWinsOutright() {
        var old = GameProgress(epoch: Date(timeIntervalSince1970: 1_000))
        for level in 1...5 { old.record(crack(level)) }
        let reset = GameProgress(epoch: Date(timeIntervalSince1970: 2_000))
        #expect(old.merged(with: reset).crackedCount == 0)
        #expect(reset.merged(with: old).crackedCount == 0)
    }

    @Test func freshInstallDoesNotWipeTheOtherDevice() {
        var phone = GameProgress(epoch: Date(timeIntervalSinceNow: -7 * 86_400))
        for level in 1...40 { phone.record(crack(level)) }
        let freshWatch = GameProgress()
        let watchAfter = freshWatch.merged(with: phone)
        #expect(watchAfter.crackedCount == 40)
        #expect(phone.merged(with: watchAfter).crackedCount == 40)
    }

    @Test func streakCountsBackFromToday() {
        var progress = GameProgress()
        for value in [2026_12_03, 2026_12_04, 2026_12_05, 2026_12_06] { progress.recordDaily(daily(value)) }
        // Today (7th) isn't done yet, so the streak still counts through yesterday.
        #expect(progress.dailyStreak(today: DayKey(value: 2026_12_07)) == 4)
        progress.recordDaily(daily(2026_12_07))
        #expect(progress.dailyStreak(today: DayKey(value: 2026_12_07)) == 5)
        #expect(progress.dailyStreak(today: DayKey(value: 2026_12_09)) == 0)
    }

    @Test func bestStreakSurvivesABreak() {
        var progress = GameProgress()
        for value in [2026_11_01, 2026_11_02, 2026_11_03, 2026_11_10, 2026_11_11] {
            progress.recordDaily(daily(value))
        }
        #expect(progress.bestDailyStreak == 3)
    }

    @Test func decodesSavesFromBeforeDailies() throws {
        let json = #"{"records":{"1":{"level":1,"seconds":12,"strikes":0,"date":0}}}"#
        let progress = try JSONDecoder().decode(GameProgress.self, from: Data(json.utf8))
        #expect(progress.crackedCount == 1)
        #expect(progress.dailies.isEmpty)
    }
}
