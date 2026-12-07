import Foundation

extension GameProgress {
    /// The highest level cracked so far, or 0.
    var highestLevel: Int { records.keys.max() ?? 0 }

    /// Every achievement earned so far, levels first.
    var earnedAchievements: [Achievement] {
        Achievement.Kind.allCases.flatMap { earned($0) }
    }

    /// Achievements of one kind earned so far, oldest first. Streak badges
    /// come from your best streak, so missing a day never takes one away.
    func earned(_ kind: Achievement.Kind) -> [Achievement] {
        switch kind {
        case .level:
            Achievement.all(.level, through: highestLevel).filter { records[$0.threshold] != nil }
        case .streak:
            Achievement.all(.streak, through: bestDailyStreak)
        }
    }

    /// The next milestone of a kind to aim for.
    func nextAchievement(_ kind: Achievement.Kind) -> Achievement {
        Achievement.next(kind, after: kind == .level ? highestLevel : bestDailyStreak)
    }

    /// How close you are to the next milestone, from 0 to 1. For levels it
    /// runs from the previous milestone; for streaks it's your current
    /// streak, since that's the one that has to get there.
    func progressToNext(_ kind: Achievement.Kind, today: DayKey = .today()) -> Double {
        let next = nextAchievement(kind)
        switch kind {
        case .level:
            let start = Achievement.previous(.level, atOrBefore: highestLevel)?.threshold ?? 0
            return Double(highestLevel - start) / Double(next.threshold - start)
        case .streak:
            return min(1, Double(dailyStreak(today: today)) / Double(next.threshold))
        }
    }
}
