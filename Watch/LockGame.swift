import Foundation
import Observation
import WatchKit

/// The rules for one attempt at a lock.
///
/// Turn the Crown: far from any gate the dial is silent, inside the warm zone
/// you feel light clicks, and on a gate you feel a distinct bump. Decoy gates
/// feel exactly like the real one, so you tap to "set" a pin and risk a strike.
@MainActor
@Observable
final class LockGame {
    enum Phase: Equatable {
        case playing
        case cracked(seconds: Double)
        case failed(reason: String)
    }

    /// What the player is feeling right now (shown visually in the simulator,
    /// which can't play haptics).
    enum Feel { case silent, warm, gate }

    let spec: LockSpec
    private let startDate = Date()
    private let store: ProgressStore

    /// Bound to the Digital Crown.
    var crownValue: Double = 0 {
        didSet { updateDial() }
    }

    private(set) var dialNumber = 0
    private(set) var pinIndex = 0
    private(set) var strikes = 0
    private(set) var phase: Phase = .playing
    private(set) var feel: Feel = .silent
    private(set) var elapsed: TimeInterval = 0
    /// A milestone this crack earned for the first time.
    private(set) var unlocked: Achievement?

    init(spec: LockSpec, store: ProgressStore = .shared) {
        self.spec = spec
        self.store = store
    }

    var tier: LockTier { spec.tier }
    var dialSize: Int { spec.rules.dialSize }
    var pinCount: Int { spec.combination.count }

    var timeRemaining: TimeInterval? {
        spec.rules.timeLimit.map { max(0, $0 - elapsed) }
    }

    private var currentGates: [Int] {
        [spec.combination[pinIndex]] + spec.decoys[pinIndex]
    }

    // MARK: - Actions

    /// Tap: commit the current number as the next pin.
    func setPin() {
        guard phase == .playing else { return }

        if dialNumber == spec.combination[pinIndex] {
            pinIndex += 1
            if pinIndex == pinCount {
                crack()
            } else {
                play(.start)
                updateFeel()
            }
        } else {
            strikes += 1
            if strikes >= LockRules.maxStrikes {
                fail("Too many strikes")
            } else {
                play(.failure)
            }
        }
    }

    /// Called a few times a second to advance the clock.
    func tick(now: Date = .now) {
        guard phase == .playing else { return }
        elapsed = now.timeIntervalSince(startDate)
        if let remaining = timeRemaining, remaining <= 0 {
            fail("Out of time")
        }
    }

    // MARK: - Private

    private func updateDial() {
        let size = dialSize
        let number = ((Int(crownValue.rounded()) % size) + size) % size
        guard number != dialNumber else { return }
        dialNumber = number
        guard phase == .playing else { return }

        updateFeel()
        switch feel {
        case .gate: play(.directionUp)
        case .warm: play(.click)
        case .silent: break
        }
    }

    private func updateFeel() {
        let nearest = currentGates
            .map { circularDistance(dialNumber, $0, size: dialSize) }
            .min() ?? .max
        feel = nearest == 0 ? .gate : (nearest <= spec.rules.warmZone ? .warm : .silent)
    }

    private func crack() {
        tick()
        phase = .cracked(seconds: elapsed)
        feel = .silent
        play(.success)
        switch spec.kind {
        case .level(let level):
            let firstTime = store.progress.records[level] == nil
            store.record(CrackRecord(level: level, seconds: elapsed, strikes: strikes, date: .now))
            if firstTime { celebrate(Achievement.milestone(.level, at: level)) }
        case .daily(let day):
            let bestBefore = store.progress.bestDailyStreak
            store.recordDaily(DailyRecord(day: day, tier: tier, seconds: elapsed, strikes: strikes))
            let bestAfter = store.progress.bestDailyStreak
            if let reached = Achievement.previous(.streak, atOrBefore: bestAfter),
               reached.threshold > bestBefore {
                celebrate(reached)
            }
        }
    }

    /// Shows a newly earned achievement, with a second haptic after the success one.
    private func celebrate(_ achievement: Achievement?) {
        guard let achievement else { return }
        unlocked = achievement
        Task {
            try? await Task.sleep(for: .milliseconds(700))
            play(.notification)
        }
    }

    private func fail(_ reason: String) {
        phase = .failed(reason: reason)
        feel = .silent
        play(.failure)
    }

    private func play(_ type: WKHapticType) {
        WKInterfaceDevice.current().play(type)
    }
}
