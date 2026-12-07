import SwiftUI

/// Achievements on the watch: what's next, then everything earned.
struct AchievementsListView: View {
    @Environment(ProgressStore.self) private var store

    var body: some View {
        let progress = store.progress

        List {
            Section("Next") {
                ForEach(Achievement.Kind.allCases, id: \.self) { kind in
                    let next = progress.nextAchievement(kind)
                    row(next, earned: false, detail: next.goal)
                }
            }
            earnedSection("Levels", progress.earned(.level), empty: "Crack your first lock to earn one.")
            earnedSection("Streaks", progress.earned(.streak), empty: "Crack 3 dailies in a row to earn one.")
        }
        .navigationTitle("Achievements")
    }

    private func earnedSection(_ title: String, _ achievements: [Achievement], empty: String) -> some View {
        Section("\(title) · \(achievements.count)") {
            if achievements.isEmpty {
                Text(empty)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            ForEach(achievements.reversed()) { achievement in
                row(achievement, earned: true, detail: achievement.detail)
            }
        }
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
