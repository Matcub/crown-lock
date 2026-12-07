import Foundation

/// One day in the streak strip.
struct StreakDay: Hashable, Sendable {
    enum State: Sendable {
        case cracked
        /// Missed, but a streak freeze kept the streak going.
        case frozen
        case missed
    }

    let day: DayKey
    let state: State
}

extension GameProgress {
    /// A streak survives one missed day, at most once every `freezeGapDays`
    /// days. Freezes are automatic: there's nothing to collect or spend.
    static let freezeGapDays = 7

    /// The current streak: days cracked in a row (frozen days keep it going
    /// but don't add to it). Today not being done yet doesn't break it, and
    /// nor does yesterday if a freeze can cover it — until today ends.
    func dailyStreak(today: DayKey = .today()) -> Int {
        let walk = streakWalk()
        guard let last = walk.lastDay else { return 0 }
        let now = today.ordinal
        if last == now || last == now - 1 { return walk.currentRun }
        if last == now - 2, Self.canFreeze(now - 1, after: walk.lastFreeze) { return walk.currentRun }
        return 0
    }

    /// The longest streak ever, counting freezes the same way.
    var bestDailyStreak: Int { streakWalk().best }

    /// Whether the streak needs today's daily: it's going, and today isn't
    /// cracked yet.
    func isStreakAtRisk(today: DayKey = .today()) -> Bool {
        dailyStreak(today: today) > 0 && daily(for: today) == nil
    }

    /// The last `count` days, oldest first.
    func recentDays(_ count: Int, today: DayKey = .today()) -> [StreakDay] {
        let walk = streakWalk()
        let now = today.ordinal
        // Yesterday counts as frozen while the streak is still alive.
        let pendingFreeze = walk.lastDay == now - 2 && dailyStreak(today: today) > 0 ? now - 1 : nil
        return (0..<count).reversed().compactMap { offset in
            guard let day = today.adding(days: -offset) else { return nil }
            let state: StreakDay.State
            if dailies[day.value] != nil {
                state = .cracked
            } else if walk.frozen.contains(day.ordinal) || day.ordinal == pendingFreeze {
                state = .frozen
            } else {
                state = .missed
            }
            return StreakDay(day: day, state: state)
        }
    }

    // MARK: - Private

    private struct StreakWalk {
        var best = 0
        var currentRun = 0
        var lastDay: Int?
        var lastFreeze: Int?
        var frozen: Set<Int> = []
    }

    /// Goes through every cracked day in order, bridging single missed days
    /// with a freeze when one is allowed.
    private func streakWalk() -> StreakWalk {
        var walk = StreakWalk()
        for day in dailies.values.map(\.day.ordinal).sorted() {
            if let previous = walk.lastDay {
                let missed = previous + 1
                if day - previous == 1 {
                    walk.currentRun += 1
                } else if day - previous == 2, Self.canFreeze(missed, after: walk.lastFreeze) {
                    walk.currentRun += 1
                    walk.lastFreeze = missed
                    walk.frozen.insert(missed)
                } else {
                    walk.currentRun = 1
                    walk.lastFreeze = nil
                }
            } else {
                walk.currentRun = 1
            }
            walk.best = max(walk.best, walk.currentRun)
            walk.lastDay = day
        }
        return walk
    }

    private static func canFreeze(_ day: Int, after lastFreeze: Int?) -> Bool {
        guard let lastFreeze else { return true }
        return day - lastFreeze >= freezeGapDays
    }
}
