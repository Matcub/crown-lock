import SwiftUI

/// Achievements on the watch: the next one to aim for, then everything earned.
struct AchievementsListView: View {
    @Environment(ProgressStore.self) private var store

    var body: some View {
        let progress = store.progress
        let next = progress.nextAchievement
        let earned = progress.earnedAchievements

        List {
            Section("Next") {
                row(next, earned: false, detail: "Crack level \(next.level)")
            }
            Section("Earned · \(earned.count)") {
                if earned.isEmpty {
                    Text("Crack your first lock to earn one.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                ForEach(earned.reversed()) { achievement in
                    row(achievement, earned: true, detail: achievement.detail)
                }
            }
        }
        .navigationTitle("Achievements")
    }

    private func row(_ achievement: Achievement, earned: Bool, detail: String) -> some View {
        HStack(spacing: 8) {
            AchievementBadge(achievement: achievement, earned: earned, size: 30)
            VStack(alignment: .leading, spacing: 1) {
                Text(achievement.title)
                    .font(.footnote.bold())
                    .foregroundStyle(earned ? .primary : .secondary)
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(earned ? "Earned" : "Not earned yet")
    }
}
