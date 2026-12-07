import Testing
@testable import CrownLock

struct LockRulesTests {
    @Test func firstLevelIsGentle() {
        let rules = LockRules.forLevel(1)
        #expect(rules.pinCount == 2)
        #expect(rules.dialSize == 40)
        #expect(rules.decoysPerPin == 0)
        #expect(rules.warmZone == 7)
        #expect(rules.timeLimit == nil)
    }

    @Test func levelsBelowOneAreTreatedAsOne() {
        #expect(LockRules.forLevel(0) == LockRules.forLevel(1))
        #expect(LockRules.forLevel(-5) == LockRules.forLevel(1))
    }

    @Test func knownLevelsSummaries() {
        #expect(LockRules.forLevel(50).summary == "4 pins · 0–69 · 2 decoys · 152s")
        #expect(LockRules.forLevel(100).summary == "5 pins · 0–99 · 4 decoys · 52s")
        #expect(LockRules.forLevel(211).summary == "8 pins · 0–99 · 8 decoys · 74s")
    }

    @Test func difficultyNeverEases() {
        var previous = LockRules.forLevel(1)
        for level in 2...1_000 {
            let rules = LockRules.forLevel(level)
            #expect(rules.pinCount >= previous.pinCount, "pins at \(level)")
            #expect(rules.dialSize >= previous.dialSize, "dial at \(level)")
            #expect(rules.decoysPerPin >= previous.decoysPerPin, "decoys at \(level)")
            #expect(rules.warmZone <= previous.warmZone, "warm zone at \(level)")
            if let limit = rules.timeLimit, let before = previous.timeLimit {
                #expect(limit / Double(rules.pinCount) <= before / Double(previous.pinCount) + 1e-9,
                        "time per pin at \(level)")
            }
            if previous.timeLimit != nil { #expect(rules.timeLimit != nil, "timer at \(level)") }
            previous = rules
        }
    }

    @Test func difficultyPlateausAt211() {
        #expect(LockRules.hardestLevel == 211)
        let hardest = LockRules.forLevel(211)
        #expect(LockRules.forLevel(210) != hardest.with(level: 210))
        #expect(LockRules.forLevel(5_000) == hardest.with(level: 5_000))
    }
}

extension LockRules {
    /// The same settings at another level number, to compare difficulty only.
    func with(level: Int) -> LockRules {
        LockRules(level: level, pinCount: pinCount, dialSize: dialSize,
                  decoysPerPin: decoysPerPin, warmZone: warmZone, timeLimit: timeLimit)
    }
}
