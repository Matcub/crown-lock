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
                    resultView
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

            Text("Turn the Crown · tap to set")
                .font(.footnote)
                .foregroundStyle(.secondary)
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

    private var statusBar: some View {
        HStack {
            // Pins set so far.
            HStack(spacing: 3) {
                ForEach(0..<game.pinCount, id: \.self) { i in
                    Circle()
                        .fill(i < game.pinIndex ? game.tier.color : .gray.opacity(0.35))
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
                ForEach(0..<LockRules.maxStrikes, id: \.self) { i in
                    Image(systemName: i < game.strikes ? "xmark" : "circle.fill")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundStyle(i < game.strikes ? .red : .gray.opacity(0.35))
                }
            }
        }
        .padding(.horizontal, 4)
    }

    @ViewBuilder
    private var resultView: some View {
        VStack(spacing: 8) {
            switch game.phase {
            case .cracked(let seconds):
                Image(systemName: "lock.open.fill")
                    .font(.title)
                    .foregroundStyle(game.tier.color)
                Text("Cracked!")
                    .font(.headline)
                Text(formatSeconds(seconds))
                    .font(.title3.monospacedDigit())
                if let achievement = game.unlocked {
                    UnlockedBanner(achievement: achievement)
                }
                Button("Done") { dismiss() }
                    .primaryGlassButtonStyle()
                    .tint(game.tier.color)
            case .failed(let reason):
                Image(systemName: "lock.fill")
                    .font(.title)
                    .foregroundStyle(.red)
                Text(reason)
                    .font(.headline)
                GlassGroup(spacing: 4) {
                    VStack(spacing: 6) {
                        Button("Try again", systemImage: "arrow.counterclockwise") {
                            // A new combination, so a retry can't reuse what you found.
                            game = LockGame(spec: game.spec.nextAttempt())
                        }
                        .primaryGlassButtonStyle()
                        .tint(game.tier.color)

                        Button("Back", role: .cancel) { dismiss() }
                            .secondaryGlassButtonStyle()
                    }
                }
            case .playing:
                EmptyView()
            }
        }
    }
}

#Preview {
    NavigationStack {
        LockGameView(spec: .make(level: 7))
    }
    .environment(ProgressStore.shared)
}
