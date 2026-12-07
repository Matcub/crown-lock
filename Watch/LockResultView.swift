import SwiftUI

/// What you see when a lock ends: the time and any new achievement if you
/// cracked it, or the reason and a retry if you didn't.
struct LockResultView: View {
    let phase: LockGame.Phase
    let tier: LockTier
    let unlocked: Achievement?
    /// A short line under the time, like "New best time".
    var note: String?
    /// Practice offers another lock instead of finishing.
    var isPractice = false
    let retry: () -> Void
    let done: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            switch phase {
            case .cracked(let seconds):
                Image(systemName: "lock.open.fill")
                    .font(.title)
                    .foregroundStyle(tier.color)
                Text("Cracked!")
                    .font(.headline)
                Text(formatSeconds(seconds))
                    .font(.title3.monospacedDigit())
                if let note {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                if let unlocked {
                    UnlockedBanner(achievement: unlocked)
                }
                if isPractice {
                    GlassGroup(spacing: 4) {
                        VStack(spacing: 6) {
                            Button("Another lock", systemImage: "arrow.triangle.2.circlepath", action: retry)
                                .primaryGlassButtonStyle()
                                .tint(tier.color)
                            Button("Done", action: done)
                                .secondaryGlassButtonStyle()
                        }
                    }
                } else {
                    Button("Done", action: done)
                        .primaryGlassButtonStyle()
                        .tint(tier.color)
                }
            case .failed(let reason):
                Image(systemName: "lock.fill")
                    .font(.title)
                    .foregroundStyle(.red)
                Text(reason)
                    .font(.headline)
                GlassGroup(spacing: 4) {
                    VStack(spacing: 6) {
                        Button("Try again", systemImage: "arrow.counterclockwise", action: retry)
                            .primaryGlassButtonStyle()
                            .tint(tier.color)

                        Button("Back", role: .cancel, action: done)
                            .secondaryGlassButtonStyle()
                    }
                }
            case .playing:
                EmptyView()
            }
        }
    }
}

#Preview("Cracked") {
    LockResultView(phase: .cracked(seconds: 42), tier: .forLevel(160),
                   unlocked: Achievement.milestone(.level, at: 160), retry: {}, done: {})
}

#Preview("Failed") {
    LockResultView(phase: .failed(reason: "Too many strikes"), tier: .forLevel(30),
                   unlocked: nil, retry: {}, done: {})
}
