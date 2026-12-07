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

    @Test func firstCrackIsTheFirstMilestone() {
        #expect(Achievement.forLevel(1)?.title == "First Crack")
        #expect(GameProgress().nextAchievement.level == 1)
        #expect(GameProgress().progressToNextAchievement == 0)
    }

    @Test func milestonesNeverRunOut() {
        var level = 0
        for _ in 0..<200 {
            let next = Achievement.next(after: level)
            #expect(next.level > level)
            level = next.level
        }
    }

    @Test func earnedFollowsCrackedLevels() {
        let progress = progress(through: 37)
        #expect(progress.earnedAchievements.map(\.level) == [1, 10, 20, 25, 30])
        #expect(progress.nextAchievement.level == 40)
        #expect(abs(progress.progressToNextAchievement - 0.7) < 1e-9)
    }
}
