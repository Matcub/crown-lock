import Foundation

/// A single lock. Generated deterministically from its kind so the watch
/// and iPhone always agree on a lock without syncing the lock itself.
struct LockSpec: Hashable, Sendable, Identifiable {
    enum Kind: Hashable, Sendable {
        case level(Int)
        /// Today's lock, at the difficulty of the level the player is on.
        case daily(DayKey)
        /// A random lock at your level with no timer or strike limit. Not saved.
        case practice(seed: Int)
        /// The guided first lock. Not saved.
        case tutorial
    }

    let kind: Kind
    /// 0 for the first try; each "Try again" gets a new combination.
    let attempt: Int
    let rules: LockRules
    let combination: [Int]
    /// decoys[i] are the false gates for pin i.
    let decoys: [[Int]]

    var id: Kind { kind }
    var tier: LockTier { rules.tier }

    var title: String {
        switch kind {
        case .level(let level): "Level \(level)"
        case .daily: "Daily"
        case .practice: "Practice"
        case .tutorial: "Tutorial"
        }
    }

    /// Whether three wrong guesses end the lock. Practice and the tutorial
    /// let you keep trying.
    var hasStrikeLimit: Bool {
        switch kind {
        case .level, .daily: true
        case .practice, .tutorial: false
        }
    }

    static func make(level: Int, attempt: Int = 0) -> LockSpec {
        make(kind: .level(level), attempt: attempt, rules: .forLevel(level),
             seed: UInt64(level) &* 0x9E37_79B9_7F4A_7C15)
    }

    /// The daily lock uses the rules of the level you're on, so it gets
    /// harder as you progress.
    static func daily(_ day: DayKey, playerLevel: Int, attempt: Int = 0) -> LockSpec {
        let rules = LockRules.forLevel(playerLevel)
        let seed = (UInt64(day.value) &* 0xD1B5_4A32_D192_ED03) ^ UInt64(rules.level)
        return make(kind: .daily(day), attempt: attempt, rules: rules, seed: seed)
    }

    /// A random lock at `playerLevel`'s difficulty, without the timer.
    static func practice(playerLevel: Int, seed: Int = .random(in: 1...Int(Int32.max))) -> LockSpec {
        make(kind: .practice(seed: seed), attempt: 0, rules: LockRules.forLevel(playerLevel).withoutTimer(),
             seed: UInt64(seed) &* 0xBF58_476D_1CE4_E5B9)
    }

    /// Two pins on a small dial with wide click zones and nothing else.
    static func tutorial(attempt: Int = 0) -> LockSpec {
        let rules = LockRules(level: 1, pinCount: 2, dialSize: 20, decoysPerPin: 0,
                              warmZone: 4, timeLimit: nil)
        return make(kind: .tutorial, attempt: attempt, rules: rules, seed: 0x7475_746F_7269_616C)
    }

    /// The same lock with a fresh combination, for "Try again".
    func nextAttempt() -> LockSpec {
        switch kind {
        case .level(let level): .make(level: level, attempt: attempt + 1)
        case .daily(let day): .daily(day, playerLevel: rules.level, attempt: attempt + 1)
        case .practice: .practice(playerLevel: rules.level)
        case .tutorial: .tutorial(attempt: attempt + 1)
        }
    }

    private static func make(kind: Kind, attempt: Int, rules: LockRules, seed: UInt64) -> LockSpec {
        var rng = SplitMix64(seed: seed &+ UInt64(attempt) &* 0xA24B_AED4_963E_E407)
        let size = rules.dialSize
        var combination: [Int] = []
        var decoys: [[Int]] = []
        var previous = 0

        for _ in 0..<rules.pinCount {
            // Keep each target well away from where the dial already sits.
            let target = pick(in: size, awayFrom: [previous], minGap: size / 5, rng: &rng)
            combination.append(target)

            var pinDecoys: [Int] = []
            for _ in 0..<rules.decoysPerPin {
                let decoy = pick(in: size, awayFrom: [target] + pinDecoys,
                                 minGap: rules.warmZone * 2 + 1, rng: &rng)
                pinDecoys.append(decoy)
            }
            decoys.append(pinDecoys)
            previous = target
        }
        return LockSpec(kind: kind, attempt: attempt, rules: rules,
                        combination: combination, decoys: decoys)
    }

    private static func pick(in size: Int, awayFrom taken: [Int], minGap: Int, rng: inout SplitMix64) -> Int {
        for _ in 0..<200 {
            let candidate = Int.random(in: 0..<size, using: &rng)
            if taken.allSatisfy({ circularDistance(candidate, $0, size: size) >= minGap }) {
                return candidate
            }
        }
        return Int.random(in: 0..<size, using: &rng)
    }
}

/// Distance between two dial numbers, going the short way round.
func circularDistance(_ first: Int, _ second: Int, size: Int) -> Int {
    let gap = abs(first - second) % size
    return min(gap, size - gap)
}
