import Foundation

/// Everything that's synced between watch and iPhone.
struct GameProgress: Codable, Equatable, Sendable {
    /// Cracked campaign locks keyed by level.
    var records: [Int: CrackRecord] = [:]
    /// Cracked daily locks keyed by day (yyyymmdd).
    var dailies: [Int: DailyRecord] = [:]
    /// Set when progress is reset. The side with the newer epoch wins
    /// outright, so a reset on one device isn't undone by the other's old
    /// data. Progress that was never reset starts in the distant past, so a
    /// fresh install merges with the other device instead of wiping it.
    var epoch: Date = .distantPast

    init(records: [Int: CrackRecord] = [:], dailies: [Int: DailyRecord] = [:], epoch: Date = .distantPast) {
        self.records = records
        self.dailies = dailies
        self.epoch = epoch
    }

    // Decoded by hand so progress saved before dailies existed still loads.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        records = try container.decodeIfPresent([Int: CrackRecord].self, forKey: .records) ?? [:]
        dailies = try container.decodeIfPresent([Int: DailyRecord].self, forKey: .dailies) ?? [:]
        epoch = try container.decodeIfPresent(Date.self, forKey: .epoch) ?? .distantPast
    }

    // MARK: Campaign

    /// The first uncracked level. Levels never run out.
    var nextLevel: Int { (records.keys.max() ?? 0) + 1 }
    var crackedCount: Int { records.count }

    var sortedRecords: [CrackRecord] {
        records.values.sorted { $0.level < $1.level }
    }

    func count(in tier: LockTier) -> Int {
        records.values.filter { $0.tier == tier }.count
    }

    var averageSeconds: Double? {
        guard !records.isEmpty else { return nil }
        return records.values.map(\.seconds).reduce(0, +) / Double(records.count)
    }

    /// Stores a run, keeping whichever is faster.
    mutating func record(_ new: CrackRecord) {
        if let old = records[new.level], old.seconds <= new.seconds { return }
        records[new.level] = new
    }

    // MARK: Daily

    func daily(for day: DayKey) -> DailyRecord? { dailies[day.value] }

    mutating func recordDaily(_ new: DailyRecord) {
        if let old = dailies[new.day.value], old.seconds <= new.seconds { return }
        dailies[new.day.value] = new
    }

    /// Consecutive days cracked, ending today (or yesterday, if today
    /// isn't done yet, so the streak doesn't look broken in the morning).
    func dailyStreak(today: DayKey = .today()) -> Int {
        var day = dailies[today.value] != nil ? today : today.adding(days: -1)
        var streak = 0
        while let current = day, dailies[current.value] != nil {
            streak += 1
            day = current.adding(days: -1)
        }
        return streak
    }

    var bestDailyStreak: Int {
        let days = dailies.values.map(\.day).sorted()
        var best = 0
        var run = 0
        var previous: DayKey?
        for day in days {
            run = (previous?.adding(days: 1) == day) ? run + 1 : 1
            best = max(best, run)
            previous = day
        }
        return best
    }

    /// The last `count` days, oldest first, with whether each was cracked.
    func recentDays(_ count: Int, today: DayKey = .today()) -> [(day: DayKey, done: Bool)] {
        (0..<count).reversed().compactMap { offset in
            guard let day = today.adding(days: -offset) else { return nil }
            return (day, dailies[day.value] != nil)
        }
    }

    // MARK: Sync

    func merged(with other: GameProgress) -> GameProgress {
        if other.epoch > epoch { return other }
        if other.epoch < epoch { return self }
        var result = self
        for record in other.records.values { result.record(record) }
        for daily in other.dailies.values { result.recordDaily(daily) }
        return result
    }
}
