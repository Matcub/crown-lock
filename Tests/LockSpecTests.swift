import Testing
@testable import CrownLock

struct LockSpecTests {
    @Test func levelLocksAreDeterministic() {
        #expect(LockSpec.make(level: 42) == LockSpec.make(level: 42))
    }

    @Test func neighbouringLevelsHaveDifferentCombinations() {
        let repeats = (2...1_000).filter {
            LockSpec.make(level: $0).combination == LockSpec.make(level: $0 - 1).combination
        }
        #expect(repeats.isEmpty)
    }

    @Test func retriesGetANewCombinationThatBothDevicesAgreeOn() {
        let first = LockSpec.make(level: 30)
        let retry = first.nextAttempt()
        #expect(retry.attempt == 1)
        #expect(retry.rules == first.rules)
        #expect(retry.combination != first.combination)
        #expect(retry == LockSpec.make(level: 30, attempt: 1))

        let day = DayKey(value: 2026_12_07)
        let daily = LockSpec.daily(day, playerLevel: 30)
        #expect(daily.nextAttempt().combination != daily.combination)
        #expect(daily.nextAttempt() == LockSpec.daily(day, playerLevel: 30, attempt: 1))
    }

    @Test func dailyLocksAreDeterministic() {
        let day = DayKey(value: 2026_12_07)
        #expect(LockSpec.daily(day, playerLevel: 30) == LockSpec.daily(day, playerLevel: 30))
        #expect(LockSpec.daily(day, playerLevel: 30).rules == LockRules.forLevel(30))
    }

    @Test(arguments: [1, 21, 36, 100, 161, 211, 500, 999])
    func locksMatchTheirRules(level: Int) {
        let spec = LockSpec.make(level: level)
        let rules = spec.rules
        #expect(spec.combination.count == rules.pinCount)
        #expect(spec.decoys.count == rules.pinCount)
        for (pin, target) in spec.combination.enumerated() {
            #expect((0..<rules.dialSize).contains(target))
            #expect(spec.decoys[pin].count == rules.decoysPerPin)
            for decoy in spec.decoys[pin] {
                #expect(circularDistance(decoy, target, size: rules.dialSize) > rules.warmZone)
            }
        }
    }

    @Test func circularDistanceGoesTheShortWay() {
        #expect(circularDistance(1, 99, size: 100) == 2)
        #expect(circularDistance(10, 10, size: 40) == 0)
        #expect(circularDistance(0, 20, size: 40) == 20)
    }
}

struct PracticeAndTutorialTests {
    @Test func practiceMatchesYourLevelWithoutATimer() {
        let spec = LockSpec.practice(playerLevel: 80, seed: 7)
        #expect(spec.rules.pinCount == LockRules.forLevel(80).pinCount)
        #expect(spec.rules.timeLimit == nil)
        #expect(!spec.hasStrikeLimit)
        #expect(spec == LockSpec.practice(playerLevel: 80, seed: 7))
    }

    @Test func tutorialIsSmallAndForgiving() {
        let spec = LockSpec.tutorial()
        #expect(spec.rules.pinCount == 2)
        #expect(spec.rules.decoysPerPin == 0)
        #expect(spec.rules.timeLimit == nil)
        #expect(!spec.hasStrikeLimit)
        #expect(spec.nextAttempt().combination != spec.combination)
    }

    @Test func campaignAndDailyKeepTheStrikeLimit() {
        #expect(LockSpec.make(level: 3).hasStrikeLimit)
        #expect(LockSpec.daily(DayKey(value: 2026_12_07), playerLevel: 3).hasStrikeLimit)
    }
}
