import SwiftUI

/// Every achievement earned so far, plus the next ones to aim for.
struct AchievementsView: View {
    @Environment(ProgressStore.self) private var store

    var body: some View {
        let progress = store.progress

        List {
            Section("Up next") {
                ForEach(Achievement.Kind.allCases, id: \.self) { kind in
                    AchievementRow(achievement: progress.nextAchievement(kind), earned: false)
                }
            }

            earnedSection(title: "Levels", achievements: progress.earned(.level),
                          empty: "Crack your first lock on your Apple Watch to earn one.")
            earnedSection(title: "Daily streaks", achievements: progress.earned(.streak),
                          empty: "Crack the daily lock 3 days in a row to earn one.")
        }
        .navigationTitle("Achievements")
    }

    private func earnedSection(title: String, achievements: [Achievement], empty: String) -> some View {
        Section {
            if achievements.isEmpty {
                Text(empty)
                    .foregroundStyle(.secondary)
            } else {
                // Newest first.
                ForEach(achievements.reversed()) { achievement in
                    AchievementRow(achievement: achievement, earned: true)
                }
            }
        } header: {
            Text("\(title) · \(achievements.count)")
        }
    }
}

private struct AchievementRow: View {
    let achievement: Achievement
    let earned: Bool

    var body: some View {
        HStack(spacing: 14) {
            AchievementBadge(achievement: achievement, earned: earned)
            VStack(alignment: .leading, spacing: 2) {
                Text(achievement.title)
                    .font(.headline)
                    .foregroundStyle(earned ? .primary : .secondary)
                Text(earned ? achievement.detail : achievement.goal)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
        .accessibilityValue(earned ? "Earned" : "Not earned yet")
    }
}

#Preview {
    NavigationStack {
        AchievementsView()
    }
    .environment(ProgressStore.shared)
}
