import SwiftUI

struct LockGameView: View {
    let spec: LockSpec
    @State private var game: LockGame
    /// Routes the Digital Crown to the dial whenever a lock is in play.
    @FocusState private var dialFocused: Bool
    @Environment(\.dismiss) private var dismiss

    init(spec: LockSpec) {
        self.spec = spec
        _game = State(initialValue: LockGame(spec: spec))
    }

    var body: some View {
        Group {
            if game.phase == .playing {
                playingView
            } else {
                // A scroll view keeps the result below the top bar, and lets
                // it scroll on small watches and large text sizes.
                ScrollView {
                    LockResultView(phase: game.phase,
                                   tier: game.tier,
                                   unlocked: game.unlocked,
                                   note: game.note,
                                   isPractice: spec.kind != .tutorial && !spec.hasStrikeLimit,
                                   retry: {
                                       // A new combination, so a retry can't reuse what you found.
                                       game = LockGame(spec: game.spec.nextAttempt())
                                   },
                                   done: { dismiss() })
                        .frame(maxWidth: .infinity)
                }
            }
        }
        // Glass buttons materialize in with the result instead of fading.
        .animation(.smooth, value: game.phase)
        .navigationTitle(spec.title)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: ObjectIdentifier(game)) {
            while !Task.isCancelled && game.phase == .playing {
                game.tick()
                try? await Task.sleep(for: .milliseconds(250))
            }
        }
    }

    private var playingView: some View {
        VStack(spacing: 6) {
            statusBar

            DialView(number: game.dialNumber,
                     size: game.dialSize,
                     tint: game.tier.color,
                     feel: game.feel)
                .contentShape(Circle())
                .onTapGesture { game.setPin() }
                .accessibilityAddTraits(.isButton)
                .accessibilityHint("Sets the current number as the next pin")

            Text(hint)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .contentTransition(.opacity)
                .animation(.smooth, value: hint)
        }
        // The Crown drives the dial only while playing, so it can scroll the result.
        // `.focusable()` must come before `.digitalCrownRotation()`. Focus is
        // claimed on appear so it comes back after "Try again", when the
        // result's scroll view had the Crown.
        .focusable()
        .focused($dialFocused)
        .onAppear { dialFocused = true }
        .digitalCrownRotation($game.crownValue,
                              from: 0,
                              through: Double(game.dialSize - 1),
                              by: 1,
                              sensitivity: .low,
                              isContinuous: true,
                              isHapticFeedbackEnabled: false)
    }

    /// The tutorial coaches you from what you're feeling; other locks keep
    /// the short reminder.
    private var hint: String {
        guard spec.kind == .tutorial else { return "Turn the Crown · tap to set" }
        switch game.feel {
        case .silent:
            return game.pinIndex == 0 ? "Turn the Crown slowly until you feel taps" : "One down! Find the next one"
        case .warm: return "Ticks mean you're close. Keep going slowly"
        case .gate: return "That stronger tick is the number. Tap the dial"
        }
    }

    private var statusBar: some View {
        HStack {
            // Pins set so far.
            HStack(spacing: 3) {
                ForEach(0..<game.pinCount, id: \.self) { pin in
                    Circle()
                        .fill(pin < game.pinIndex ? game.tier.color : .gray.opacity(0.35))
                        .frame(width: 6, height: 6)
                }
            }
            Spacer()
            if let remaining = game.timeRemaining {
                Text(formatSeconds(remaining))
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(remaining < 10 ? .red : .primary)
                Spacer()
            }
            // Strikes left.
            HStack(spacing: 2) {
                ForEach(0..<LockRules.maxStrikes, id: \.self) { strike in
                    Image(systemName: strike < game.strikes ? "xmark" : "circle.fill")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundStyle(strike < game.strikes ? .red : .gray.opacity(0.35))
                }
            }
        }
        .padding(.horizontal, 4)
    }
}

#Preview {
    NavigationStack {
        LockGameView(spec: .make(level: 7))
    }
    .environment(ProgressStore.shared)
}
