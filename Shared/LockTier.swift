import Foundation

/// A named stretch of ten levels: Tin, Lead, Zinc … Diamond … Vault.
///
/// There are 100 tiers. The first 99 cover levels 1–990; the last, Vault,
/// starts at 991 and never ends. A tier only names a stretch of levels;
/// the difficulty comes from `LockRules`. Saved as its number (1–100).
struct LockTier: Hashable, Comparable, Sendable, Identifiable {
    static let levelsPerTier = 10
    static var count: Int { catalog.count }

    static let allCases: [LockTier] = (1...count).map { LockTier(number: $0) }
    static var last: LockTier { LockTier(number: count) }

    /// 1-based position, clamped to the catalog.
    let number: Int

    init(number: Int) {
        self.number = min(max(number, 1), Self.count)
    }

    var id: Int { number }

    static func < (lhs: LockTier, rhs: LockTier) -> Bool { lhs.number < rhs.number }

    static func forLevel(_ level: Int) -> LockTier {
        LockTier(number: max(0, level - 1) / levelsPerTier + 1)
    }

    var firstLevel: Int { (number - 1) * Self.levelsPerTier + 1 }

    /// Whether this is the last tier, which never ends.
    var isEndless: Bool { number == Self.count }

    /// Levels in this tier, or nil for the last tier, which never ends.
    var levelCount: Int? { isEndless ? nil : Self.levelsPerTier }

    var name: String { Self.catalog[number - 1].name }

    /// The tier's color as 0xRRGGBB; `TierStyle` turns it into a `Color`.
    var hexColor: UInt32 { Self.catalog[number - 1].color }
}

extension LockTier: Codable {
    init(from decoder: Decoder) throws {
        self.init(number: try decoder.singleValueContainer().decode(Int.self))
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(number)
    }
}
