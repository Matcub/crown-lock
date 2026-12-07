import Foundation

extension Achievement {
    // MARK: - Levels

    /// Level milestones: a few named ones, then one for clearing each of the
    /// 99 tiers before the Vault, then one every 100 levels after 1,000.
    static func levelMilestone(at level: Int) -> Achievement? {
        if let named = namedLevels[level] { return named }
        guard level > legendLevel, level.isMultiple(of: 100) else { return nil }
        return Achievement(kind: .level, threshold: level,
                           title: "Level \(level.formatted())",
                           detail: "Cracked level \(level.formatted())",
                           symbol: level.isMultiple(of: 500) ? "crown.fill" : "trophy.fill")
    }

    private static let legendLevel = 1_000

    private static let namedLevels: [Int: Achievement] = {
        let special = [
            Achievement(kind: .level, threshold: 1, title: "First Crack",
                        detail: "Cracked your first lock", symbol: "lock.open.fill"),
            Achievement(kind: .level, threshold: 25, title: "Quarter Century",
                        detail: "Cracked level 25", symbol: "star.fill"),
            Achievement(kind: .level, threshold: LockRules.hardestLevel, title: "Maximum Security",
                        detail: "Cracked a lock at the hardest settings", symbol: "bolt.shield.fill"),
            Achievement(kind: .level, threshold: legendLevel, title: "Legend of the Vault",
                        detail: "Cracked level \(legendLevel.formatted())", symbol: "infinity"),
        ]
        // Finishing each tier before the Vault, which never ends.
        let cleared = LockTier.allCases.compactMap { tier -> Achievement? in
            guard let count = tier.levelCount else { return nil }
            return Achievement(kind: .level, threshold: tier.firstLevel + count - 1,
                               title: "\(tier.name) Cleared",
                               detail: "Cracked every \(tier.name) lock",
                               symbol: tier.symbol)
        }
        // Special ones win if a level has both.
        return Dictionary((special + cleared).map { ($0.threshold, $0) },
                          uniquingKeysWith: { first, _ in first })
    }()

    // MARK: - Daily streaks

    /// Streak milestones: named ones up to a year, then one every year.
    static func streakMilestone(at days: Int) -> Achievement? {
        if let named = namedStreaks[days] { return named }
        guard days > daysPerYear, days.isMultiple(of: daysPerYear) else { return nil }
        let years = days / daysPerYear
        return Achievement(kind: .streak, threshold: days,
                           title: "\(years) Years of Locks",
                           detail: "Cracked the daily every day for \(years) years",
                           symbol: "flame.circle.fill")
    }

    private static let daysPerYear = 365

    private static let namedStreaks: [Int: Achievement] = {
        let list: [(days: Int, title: String, symbol: String)] = [
            (3, "Warming Up", "flame"),
            (7, "Full Week", "flame.fill"),
            (14, "Fortnight", "flame.fill"),
            (30, "Month of Locks", "calendar"),
            (60, "Two Months", "calendar"),
            (100, "Triple Digits", "rosette"),
            (182, "Half a Year", "calendar.circle"),
            (daysPerYear, "Year of Locks", "flame.circle.fill"),
        ]
        return Dictionary(uniqueKeysWithValues: list.map { item in
            (item.days, Achievement(kind: .streak, threshold: item.days, title: item.title,
                                    detail: "Cracked the daily \(item.days) days in a row",
                                    symbol: item.symbol))
        })
    }()
}
