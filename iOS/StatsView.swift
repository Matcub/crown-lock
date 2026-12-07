import SwiftUI

struct StatsView: View {
    @Environment(ProgressStore.self) private var store

    var body: some View {
        let progress = store.progress

        NavigationStack {
            List {
                Section {
                    LabeledContent("Locks cracked", value: "\(progress.crackedCount)")
                    LabeledContent("Current level", value: "\(progress.nextLevel)")
                    LabeledContent("Average time", value: progress.averageSeconds.map(formatSeconds) ?? "—")
                    LabeledContent("Flawless cracks",
                                   value: "\(progress.records.values.filter { $0.strikes == 0 }.count)")
                }

                Section("Achievements") {
                    NavigationLink {
                        AchievementsView()
                    } label: {
                        LabeledContent("Earned", value: "\(progress.earnedAchievements.count)")
                    }
                    nextAchievementRow(progress, kind: .level)
                    nextAchievementRow(progress, kind: .streak)
                }

                ProgressCharts(progress: progress)

                Section("Daily locks") {
                    LabeledContent("Current streak", value: "\(progress.dailyStreak()) days")
                    LabeledContent("Best streak", value: "\(progress.bestDailyStreak) days")
                    LabeledContent("Dailies cracked", value: "\(progress.dailies.count)")
                }

                Section("By tier · \(LockTier.forLevel(progress.nextLevel).number) of \(LockTier.count)") {
                    // Only tiers you've reached; there are 100.
                    ForEach(LockTier.allCases.filter { $0 <= LockTier.forLevel(progress.nextLevel) }) { tier in
                        HStack {
                            Label(tier.name, systemImage: tier.symbol)
                                .foregroundStyle(tier.color)
                            Spacer()
                            Text(tier.levelCount.map { "\(progress.count(in: tier)) / \($0)" }
                                 ?? "\(progress.count(in: tier)) · endless")
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("How to play") {
                    Text("""
                    Turn the Digital Crown slowly. Far from a gate the dial is silent; close to one you'll feel \
                    light clicks; right on it you'll feel a firm bump. Tap the dial to set that number.
                    """)
                    Text("""
                    From level 21, some gates are decoys that feel the same, and from level 36 there's a time \
                    limit. A wrong guess is a strike, and three strikes lock you out.
                    """)
                    Text("""
                    Every day there's one daily lock, set to the tier you've reached. Crack it on \
                    consecutive days to build a streak, and earn badges at 3, 7, 14 and 30 days and beyond.
                    """)
                }
                .font(.subheadline)
            }
            .navigationTitle("Stats")
        }
    }

    private func nextAchievementRow(_ progress: GameProgress, kind: Achievement.Kind) -> some View {
        let next = progress.nextAchievement(kind)

        return HStack(spacing: 14) {
            AchievementBadge(achievement: next, earned: false, size: 36)
            VStack(alignment: .leading, spacing: 4) {
                Text("Next: \(next.title)")
                    .font(.subheadline.weight(.semibold))
                ProgressView(value: progress.progressToNext(kind))
                    .tint(next.color)
                Text(kind == .streak
                     ? "\(next.goal) · now \(progress.dailyStreak()) days"
                     : next.goal)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    StatsView()
        .environment(ProgressStore.shared)
}
