import Foundation
import Observation
import WatchKit

/// The rules for one attempt at a lock.
///
/// Turn the Crown: far from any gate the dial is silent, and inside a click
/// zone you feel light ticks. On the real number the tick is stronger; on a
/// decoy it stays light, so you only know once you're exactly on it. Tapping
/// a decoy costs a strike.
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
    enum Feel: Equatable {
        case silent
        /// Inside a click zone. Feels the same near the real number and a decoy.
        case warm
        /// Exactly on a gate.
        case gate(real: Bool)

        /// Single ticks only: no buzz, no double tap. watchOS has no strength
        /// setting, so the stronger tick is the firmer `.start` tap.
        var haptic: WKHapticType? {
            switch self {
            case .silent: nil
            case .warm, .gate(real: false): .click
            case .gate(real: true): .start
            }
        }

        var sound: SoundPlayer.Sound? {
            switch self {
            case .silent: nil
            case .warm, .gate(real: false): .tickLight
            case .gate(real: true): .tickStrong
            }
        }
    }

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
    /// A short line for the result screen, like "New best time".
    private(set) var note: String?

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
                SoundPlayer.shared.play(.pinSet)
                updateFeel()
            }
        } else {
            strikes += 1
            if spec.hasStrikeLimit && strikes >= LockRules.maxStrikes {
                fail("Too many strikes")
            } else {
                play(.failure)
                SoundPlayer.shared.play(.strike)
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
        if let haptic = feel.haptic { play(haptic) }
        if let sound = feel.sound { SoundPlayer.shared.play(sound) }
    }

    private func updateFeel() {
        let toReal = circularDistance(dialNumber, spec.combination[pinIndex], size: dialSize)
        let toDecoy = spec.decoys[pinIndex]
            .map { circularDistance(dialNumber, $0, size: dialSize) }
            .min() ?? .max
        // Click zones never overlap (decoys are generated apart), so the
        // nearer gate decides.
        let real = toReal <= toDecoy
        let nearest = min(toReal, toDecoy)
        if nearest == 0 {
            feel = .gate(real: real)
        } else if nearest <= spec.rules.warmZone {
            feel = .warm
        } else {
            feel = .silent
        }
    }

    private func crack() {
        tick()
        phase = .cracked(seconds: elapsed)
        feel = .silent
        play(.success)
        SoundPlayer.shared.play(.open)
        switch spec.kind {
        case .level(let level):
            let previousBest = store.progress.records[level]?.seconds
            store.record(CrackRecord(level: level, seconds: elapsed, strikes: strikes, date: .now))
            if let previousBest {
                note = elapsed < previousBest ? "New best time" : "Best: \(formatSeconds(previousBest))"
            } else {
                celebrate(Achievement.milestone(.level, at: level))
            }
        case .daily(let day):
            let bestBefore = store.progress.bestDailyStreak
            store.recordDaily(DailyRecord(day: day, tier: tier, seconds: elapsed, strikes: strikes))
            let bestAfter = store.progress.bestDailyStreak
            if let reached = Achievement.previous(.streak, atOrBefore: bestAfter),
               reached.threshold > bestBefore {
                celebrate(reached)
            }
        case .practice:
            break
        case .tutorial:
            TutorialState.markDone()
            note = "Later locks add decoys. On a decoy's number the tick stays light; only the real one ticks stronger."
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
        SoundPlayer.shared.play(.fail)
    }

    private func play(_ type: WKHapticType) {
        WKInterfaceDevice.current().play(type)
    }
}
