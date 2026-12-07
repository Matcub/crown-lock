import Foundation

/// Ten bands of ten levels; the last, Vault, starts at 91 and never ends.
/// A tier names a stretch of levels; the difficulty comes from `LockRules`.
enum LockTier: Int, Codable, CaseIterable, Sendable, Comparable {
    case brass = 1, copper, bronze, iron, steel, chrome, titanium, gold, obsidian, vault

    static let levelsPerTier = 10

    static func < (lhs: LockTier, rhs: LockTier) -> Bool { lhs.rawValue < rhs.rawValue }

    static func forLevel(_ level: Int) -> LockTier {
        let index = max(0, level - 1) / levelsPerTier + 1
        return LockTier(rawValue: min(index, LockTier.vault.rawValue)) ?? .vault
    }

    var firstLevel: Int { (rawValue - 1) * Self.levelsPerTier + 1 }

    /// Levels in this tier, or nil for Vault, which never ends.
    var levelCount: Int? { self == .vault ? nil : Self.levelsPerTier }

    var name: String {
        switch self {
        case .brass: "Brass"
        case .copper: "Copper"
        case .bronze: "Bronze"
        case .iron: "Iron"
        case .steel: "Steel"
        case .chrome: "Chrome"
        case .titanium: "Titanium"
        case .gold: "Gold"
        case .obsidian: "Obsidian"
        case .vault: "Vault"
        }
    }
}
