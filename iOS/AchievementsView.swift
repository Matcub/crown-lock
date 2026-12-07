import SwiftUI

/// Every milestone earned so far, plus the next few to aim for.
struct AchievementsView: View {
    @Environment(ProgressStore.self) private var store

    var body: some View {
        let progress = store.progress
        let earned = progress.earnedAchievements
        let upcoming = upcomingAchievements(after: progress.highestLevel, count: 3)

        List {
            Section("Up next") {
                ForEach(upcoming) { achievement in
                    AchievementRow(achievement: achievement, earned: false)
                }
            }

            Section {
                if earned.isEmpty {
                    Text("Crack your first lock on your Apple Watch to earn one.")
                        .foregroundStyle(.secondary)
                } else {
                    // Newest first.
                    ForEach(earned.reversed()) { achievement in
                        AchievementRow(achievement: achievement, earned: true)
                    }
                }
            } header: {
                Text("Earned · \(earned.count)")
            }
        }
        .navigationTitle("Achievements")
    }

    private func upcomingAchievements(after level: Int, count: Int) -> [Achievement] {
        var result: [Achievement] = []
        var last = level
        while result.count < count {
            let next = Achievement.next(after: last)
            result.append(next)
            last = next.level
        }
        return result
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
                Text(earned ? achievement.detail : "Crack level \(achievement.level)")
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
