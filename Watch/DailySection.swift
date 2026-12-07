import SwiftUI

/// Today's daily lock: a button until it's cracked, then the result and streak.
struct DailySection: View {
    let record: DailyRecord?
    let streak: Int
    /// The rules today's daily will be played at, from your current level.
    let rules: LockRules
    let play: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            if let record {
                Label("Daily cracked", systemImage: "checkmark.seal.fill")
                    .font(.headline)
                    .foregroundStyle(record.tier.color)
                Text("\(formatSeconds(record.seconds)) · \(record.tier.name)")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
                Text("New lock tomorrow")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                Button("Daily lock", systemImage: "calendar", action: play)
                    .secondaryGlassButtonStyle()
                Text("\(rules.tier.name) · \(rules.summary)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            if streak > 0 {
                Label("\(streak)-day streak", systemImage: "flame.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
            }
        }
        .accessibilityElement(children: .contain)
    }
}
