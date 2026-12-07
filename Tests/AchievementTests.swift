import Foundation
import Testing
@testable import CrownLock

struct AchievementTests {
    private func progress(through level: Int) -> GameProgress {
        var progress = GameProgress()
        guard level > 0 else { return progress }
        for value in 1...level {
            progress.record(CrackRecord(level: value, seconds: 30, strikes: 0, date: .now))
        }
        return progress
    }

    private func progress(streakDays days: Int, endingOn last: Int = 2026_12_07) -> GameProgress {
        var progress = GameProgress()
        var day: DayKey? = DayKey(value: last)
        for _ in 0..<days {
            guard let current = day else { break }
            progress.recordDaily(DailyRecord(day: current, tier: .forLevel(1), seconds: 40, strikes: 0))
            day = current.adding(days: -1)
        }
        return progress
    }

    // MARK: Levels

    @Test func namedLevelMilestones() {
        #expect(Achievement.milestone(.level, at: 1)?.title == "First Crack")
        #expect(Achievement.milestone(.level, at: 25)?.title == "Quarter Century")
        #expect(Achievement.milestone(.level, at: 211)?.title == "Maximum Security")
        #expect(Achievement.milestone(.level, at: 1_000)?.title == "Legend of the Vault")
        #expect(Achievement.milestone(.level, at: 1_100)?.title == "Level \(1_100.formatted())")
        #expect(Achievement.milestone(.level, at: 1_150) == nil)
    }

    @Test func everyTierBeforeTheVaultHasAClearedBadge() {
        let cleared = Achievement.all(.level, through: 990).filter { $0.title.hasSuffix(" Cleared") }
        #expect(cleared.count == 99)
        #expect(Achievement.milestone(.level, at: 10)?.title == "Tin Cleared")
        #expect(Achievement.milestone(.level, at: 620)?.title == "Diamond Cleared")
        #expect(Achievement.milestone(.level, at: 990)?.title == "Mythic Cleared")
    }

    @Test func maximumSecurityFollowsTheRules() {
        #expect(LockRules.hardestLevel == 211)
        #expect(Achievement.milestone(.level, at: LockRules.hardestLevel)?.title == "Maximum Security")
    }

    @Test(arguments: Achievement.Kind.allCases)
    func milestonesNeverRunOut(kind: Achievement.Kind) {
        var value = 0
        for _ in 0..<150 {
            let next = Achievement.next(kind, after: value)
            #expect(next.threshold > value)
            value = next.threshold
        }
    }

    @Test func earnedLevelsFollowCrackedLevels() {
        let progress = progress(through: 37)
        #expect(progress.earned(.level).map(\.threshold) == [1, 10, 20, 25, 30])
        #expect(progress.nextAchievement(.level).threshold == 40)
        #expect(abs(progress.progressToNext(.level) - 0.7) < 1e-9)
    }

    @Test func freshProgressAimsForFirstCrack() {
        #expect(GameProgress().nextAchievement(.level).title == "First Crack")
        #expect(GameProgress().progressToNext(.level) == 0)
        #expect(GameProgress().earnedAchievements.isEmpty)
    }

    // MARK: Streaks

    @Test func namedStreakMilestones() {
        #expect(Achievement.milestone(.streak, at: 3)?.title == "Warming Up")
        #expect(Achievement.milestone(.streak, at: 7)?.title == "Full Week")
        #expect(Achievement.milestone(.streak, at: 365)?.title == "Year of Locks")
        #expect(Achievement.milestone(.streak, at: 730)?.title == "2 Years of Locks")
        #expect(Achievement.milestone(.streak, at: 8) == nil)
    }

    @Test func earnedStreaksComeFromTheBestStreak() {
        var progress = progress(streakDays: 8, endingOn: 2026_11_20)
        // A later, shorter streak doesn't take the earlier badges away.
        progress.recordDaily(DailyRecord(day: DayKey(value: 2026_12_07), tier: .forLevel(1),
                                         seconds: 40, strikes: 0))
        #expect(progress.earned(.streak).map(\.title) == ["Warming Up", "Full Week"])
        #expect(progress.nextAchievement(.streak).threshold == 14)
        let today = DayKey(value: 2026_12_07)
        #expect(abs(progress.progressToNext(.streak, today: today) - 1.0 / 14) < 1e-9)
    }

    @Test func achievementsHaveUniqueIDs() {
        let all = Achievement.all(.level, through: 2_000) + Achievement.all(.streak, through: 1_000)
        #expect(Set(all.map(\.id)).count == all.count)
    }
}
