import Foundation

/// A badge for cracking a milestone level.
///
/// Achievements aren't stored anywhere: one is earned when its level is in
/// `GameProgress.records`, so they sync and reset along with progress.
/// Levels never end, and neither do milestones: past the named ones there's
/// one every 100 levels.
struct Achievement: Identifiable, Hashable, Sendable {
    let level: Int
    let title: String
    let detail: String
    let symbol: String

    var id: Int { level }
    var tier: LockTier { .forLevel(level) }

    /// The achievement for cracking exactly `level`, if it's a milestone.
    static func forLevel(_ level: Int) -> Achievement? {
        if let named = named[level] { return named }
        guard level > lastNamedLevel, level.isMultiple(of: 100) else { return nil }
        return Achievement(level: level,
                           title: "Level \(level)",
                           detail: "Cracked level \(level)",
                           symbol: level.isMultiple(of: 500) ? "crown.fill" : "trophy.fill")
    }

    /// Every milestone from level 1 through `level`, in order.
    static func all(through level: Int) -> [Achievement] {
        guard level >= 1 else { return [] }
        return (1...level).compactMap(forLevel)
    }

    /// The first milestone after `level`. There's always one.
    static func next(after level: Int) -> Achievement {
        var candidate = max(level, 0) + 1
        while true {
            if let achievement = forLevel(candidate) { return achievement }
            candidate += 1
        }
    }

    /// The milestone at or before `level`, if any.
    static func previous(atOrBefore level: Int) -> Achievement? {
        var candidate = level
        while candidate >= 1 {
            if let achievement = forLevel(candidate) { return achievement }
            candidate -= 1
        }
        return nil
    }

    // MARK: - Named milestones

    private static let named: [Int: Achievement] = {
        var list = [
            Achievement(level: 1, title: "First Crack",
                        detail: "Cracked your first lock", symbol: "lock.open.fill"),
            Achievement(level: 25, title: "Quarter Century",
                        detail: "Cracked level 25", symbol: "star.fill"),
            Achievement(level: 100, title: "Centurion",
                        detail: "Cracked level 100", symbol: "rosette"),
            Achievement(level: 150, title: "Deep Vault",
                        detail: "Cracked level 150", symbol: "sparkles"),
            Achievement(level: 200, title: "Double Century",
                        detail: "Cracked level 200", symbol: "medal.fill"),
            Achievement(level: 211, title: "Maximum Security",
                        detail: "Cracked a lock at the hardest settings", symbol: "bolt.shield.fill"),
            Achievement(level: 250, title: "Safecracker",
                        detail: "Cracked level 250", symbol: "flame.fill"),
            Achievement(level: 1000, title: "Legend of the Vault",
                        detail: "Cracked level 1,000", symbol: "infinity"),
        ]
        // Finishing each tier before Vault, which never ends.
        for tier in LockTier.allCases {
            guard let count = tier.levelCount else { continue }
            list.append(Achievement(level: tier.firstLevel + count - 1,
                                    title: "\(tier.name) Cleared",
                                    detail: "Cracked every \(tier.name) lock",
                                    symbol: tier.symbol))
        }
        return Dictionary(list.map { ($0.level, $0) }, uniquingKeysWith: { first, _ in first })
    }()

    private static let lastNamedLevel = 250
}
