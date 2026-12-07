import Foundation

/// A badge for reaching a milestone: cracking a level, or keeping a daily
/// streak going.
///
/// Achievements aren't stored anywhere. They're worked out from
/// `GameProgress`, so they sync and reset along with it. Both kinds go on
/// forever: past the named milestones there's one every 100 levels and
/// one for every year of streak.
struct Achievement: Identifiable, Hashable, Sendable {
    enum Kind: String, Sendable, CaseIterable {
        /// Earned by cracking level `threshold`.
        case level
        /// Earned by a daily streak of `threshold` days.
        case streak
    }

    let kind: Kind
    let threshold: Int
    let title: String
    let detail: String
    let symbol: String

    var id: String { "\(kind.rawValue)-\(threshold)" }

    /// What it takes to earn this one.
    var goal: String {
        switch kind {
        case .level: "Crack level \(threshold.formatted())"
        case .streak: "Reach a \(threshold)-day streak"
        }
    }

    /// The milestone at exactly `value`, if there is one.
    static func milestone(_ kind: Kind, at value: Int) -> Achievement? {
        switch kind {
        case .level: levelMilestone(at: value)
        case .streak: streakMilestone(at: value)
        }
    }

    /// Every milestone from 1 through `value`, in order.
    static func all(_ kind: Kind, through value: Int) -> [Achievement] {
        guard value >= 1 else { return [] }
        return (1...value).compactMap { milestone(kind, at: $0) }
    }

    /// The first milestone after `value`. There's always one.
    static func next(_ kind: Kind, after value: Int) -> Achievement {
        var candidate = max(value, 0) + 1
        while true {
            if let achievement = milestone(kind, at: candidate) { return achievement }
            candidate += 1
        }
    }

    /// The last milestone at or before `value`, if any.
    static func previous(_ kind: Kind, atOrBefore value: Int) -> Achievement? {
        var candidate = value
        while candidate >= 1 {
            if let achievement = milestone(kind, at: candidate) { return achievement }
            candidate -= 1
        }
        return nil
    }
}
