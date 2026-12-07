import Foundation

/// One cracked daily lock.
struct DailyRecord: Codable, Hashable, Sendable, Identifiable {
    let day: DayKey
    /// The tier the daily was played at (it follows your level).
    let tier: LockTier
    var seconds: Double
    var strikes: Int

    var id: DayKey { day }
}
