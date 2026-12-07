import SwiftUI

/// Shown on the result screen when a crack earns a milestone.
struct UnlockedBanner: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: 8) {
            AchievementBadge(achievement: achievement, size: 30)
            VStack(alignment: .leading, spacing: 0) {
                Text("Achievement")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(achievement.title)
                    .font(.footnote.bold())
                    .foregroundStyle(achievement.tier.color)
            }
            Spacer(minLength: 0)
        }
        .padding(8)
        .background(achievement.tier.color.opacity(0.15), in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Achievement unlocked: \(achievement.title)")
    }
}
