import Foundation

/// One cracked campaign lock, with the best run so far.
struct CrackRecord: Codable, Hashable, Sendable, Identifiable {
    let level: Int
    var seconds: Double
    var strikes: Int
    var date: Date

    var id: Int { level }
    var tier: LockTier { LockTier.forLevel(level) }
}
