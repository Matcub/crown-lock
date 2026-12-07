import Foundation

/// What a widget or complication shows, worked out for one day.
struct WidgetSummary: Equatable, Sendable {
    let level: Int
    let tier: LockTier
    let streak: Int
    let dailyDone: Bool
    let streakAtRisk: Bool
    let nextAchievement: Achievement
    let achievementProgress: Double

    init(progress: GameProgress, today: DayKey) {
        level = progress.nextLevel
        tier = LockRules.forLevel(progress.nextLevel).tier
        streak = progress.dailyStreak(today: today)
        dailyDone = progress.daily(for: today) != nil
        streakAtRisk = progress.isStreakAtRisk(today: today)
        nextAchievement = progress.nextAchievement(.level)
        achievementProgress = progress.progressToNext(.level, today: today)
    }

    /// One short line about today's daily.
    var dailyLine: String {
        if dailyDone { return streak > 1 ? "Daily done · \(streak) days" : "Daily done" }
        if streakAtRisk { return "Daily open · \(streak)-day streak" }
        return "Daily lock ready"
    }

    static let placeholder = WidgetSummary(progress: GameProgress(), today: DayKey(value: 2026_01_01))
}
