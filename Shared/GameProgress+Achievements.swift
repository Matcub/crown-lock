import Foundation

extension GameProgress {
    /// The highest level cracked so far, or 0.
    var highestLevel: Int { records.keys.max() ?? 0 }

    /// Achievements earned so far, oldest first.
    var earnedAchievements: [Achievement] {
        Achievement.all(through: highestLevel).filter { records[$0.level] != nil }
    }

    /// The next milestone to aim for.
    var nextAchievement: Achievement { Achievement.next(after: highestLevel) }

    /// How far you are from the last milestone to the next, from 0 to 1.
    var progressToNextAchievement: Double {
        let start = Achievement.previous(atOrBefore: highestLevel)?.level ?? 0
        let end = nextAchievement.level
        return Double(highestLevel - start) / Double(end - start)
    }
}
