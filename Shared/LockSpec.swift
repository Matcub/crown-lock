import Foundation

/// A single lock. Generated deterministically from its kind so the watch
/// and iPhone always agree on a lock without syncing the lock itself.
struct LockSpec: Hashable, Sendable, Identifiable {
    enum Kind: Hashable, Sendable {
        case level(Int)
        /// Today's lock, at the difficulty of the level the player is on.
        case daily(DayKey)
    }

    let kind: Kind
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
        }
    }

    static func make(level: Int) -> LockSpec {
        make(kind: .level(level), rules: .forLevel(level),
             seed: UInt64(level) &* 0x9E37_79B9_7F4A_7C15)
    }

    /// The daily lock uses the rules of the level you're on, so it gets
    /// harder as you progress.
    static func daily(_ day: DayKey, playerLevel: Int) -> LockSpec {
        let rules = LockRules.forLevel(playerLevel)
        let seed = (UInt64(day.value) &* 0xD1B5_4A32_D192_ED03) ^ UInt64(rules.level)
        return make(kind: .daily(day), rules: rules, seed: seed)
    }

    private static func make(kind: Kind, rules: LockRules, seed: UInt64) -> LockSpec {
        var rng = SplitMix64(seed: seed)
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
        return LockSpec(kind: kind, rules: rules, combination: combination, decoys: decoys)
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
func circularDistance(_ a: Int, _ b: Int, size: Int) -> Int {
    let d = abs(a - b) % size
    return min(d, size - d)
}
