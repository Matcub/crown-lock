import Foundation

/// How hard one level is, as a function of the level number alone.
///
/// Levels never end. Every setting only gets harder (the timer is fair per
/// pin: it never gives you more seconds per pin than the level before), and
/// each one steps up at a different level, so something tightens every few
/// levels instead of everything jumping at once. From `hardestLevel` on, every
/// setting has reached its hardest value and levels stay at that difficulty.
/// Tiers (`LockTier`) just name stretches of levels.
struct LockRules: Hashable, Sendable {
    static let maxStrikes = 3
    /// First level with decoy gates.
    static let firstDecoyLevel = 21
    /// First level with a time limit.
    static let firstTimedLevel = 36

    // Hard ceilings that keep a lock possible to read and solve on a watch.
    private static let maxPins = 8
    private static let maxDial = 100
    private static let maxDecoys = 8
    private static let minWarmZone = 1
    /// Seconds a pin needs at minimum, plus a fixed allowance per lock.
    private static let secondsPerPin: TimeInterval = 8
    private static let baseSeconds: TimeInterval = 10

    let level: Int
    /// How many numbers make up the combination.
    let pinCount: Int
    /// Numbers on the dial (0..<dialSize).
    let dialSize: Int
    /// False gates per pin. Their click zone feels like the real one's; only
    /// the real number gives the stronger tick.
    let decoysPerPin: Int
    /// How far (in numbers) from a gate you start feeling clicks.
    let warmZone: Int
    let timeLimit: TimeInterval?

    var tier: LockTier { .forLevel(level) }

    /// The first level where every setting is at its hardest (211 today).
    /// Worked out from the rules, so it follows any change to the curve.
    static let hardestLevel: Int = {
        let hardest = forLevel(1_000_000)
        var level = 1
        while !forLevel(level).hasSameSettings(as: hardest) { level += 1 }
        return level
    }()

    /// The same settings with no time limit, for practice.
    func withoutTimer() -> LockRules {
        LockRules(level: level, pinCount: pinCount, dialSize: dialSize,
                  decoysPerPin: decoysPerPin, warmZone: warmZone, timeLimit: nil)
    }

    /// Whether two levels play the same, ignoring the level number.
    func hasSameSettings(as other: LockRules) -> Bool {
        pinCount == other.pinCount && dialSize == other.dialSize
            && decoysPerPin == other.decoysPerPin && warmZone == other.warmZone
            && timeLimit == other.timeLimit
    }

    static func forLevel(_ level: Int) -> LockRules {
        let level = max(level, 1)
        let steps = level - 1

        // 2 pins → 3 at 16 → 4 at 41 → 5 at 71 → 6 at 121 → 7 at 161 → 8 at 211.
        let pinThresholds = [16, 41, 71, 121, 161, 211]
        let pinCount = min(maxPins, 2 + pinThresholds.filter { level >= $0 }.count)
        // 40 numbers, +10 every 15 levels (16, 31, 46, 61, 76, 91) up to 100.
        let dialSize = min(maxDial, 40 + 10 * (steps / 15))
        // No decoys before level 21, then one more every 20 levels, up to 8 (level 161).
        let decoys = level < firstDecoyLevel ? 0 : min(maxDecoys, 1 + (level - firstDecoyLevel) / 20)
        // Clicks start 7 away, narrowing by one at 11, 31, 51, 71, 91 and 111.
        let warmZone = max(minWarmZone, 7 - (level + 9) / 20)
        // From level 36: 3 minutes, 2 seconds less each level, but never less
        // than a fair floor for the number of pins.
        let floor = baseSeconds + secondsPerPin * Double(pinCount)
        let timeLimit: TimeInterval? = level < firstTimedLevel
            ? nil
            : max(floor, 180 - Double(level - firstTimedLevel) * 2)

        return LockRules(level: level, pinCount: pinCount, dialSize: dialSize,
                         decoysPerPin: decoys, warmZone: warmZone, timeLimit: timeLimit)
    }

    /// One-line summary of what makes this level hard.
    var summary: String {
        var parts = ["\(pinCount) pins", "0–\(dialSize - 1)"]
        if decoysPerPin > 0 { parts.append("\(decoysPerPin) decoy\(decoysPerPin == 1 ? "" : "s")") }
        if let timeLimit { parts.append("\(Int(timeLimit))s") }
        return parts.joined(separator: " · ")
    }
}
