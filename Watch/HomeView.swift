import SwiftUI

struct HomeView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var activeLock: LockSpec?
    /// Refreshed when the app comes back, so the daily rolls over at midnight.
    @State private var today = DayKey.today()

    var body: some View {
        let progress = store.progress
        let level = progress.nextLevel
        let rules = LockRules.forLevel(level)

        // In a scroll view the content starts below the large title
        // instead of overlapping it.
        ScrollView {
            VStack(spacing: 14) {
                campaign(rules: rules, cracked: progress.crackedCount)

                DailySection(record: progress.daily(for: today),
                             streak: progress.dailyStreak(today: today),
                             rules: rules) {
                    activeLock = .daily(today, playerLevel: level)
                }

                NavigationLink {
                    AchievementsListView()
                } label: {
                    Label("Achievements · \(progress.earnedAchievements.count)", systemImage: "trophy.fill")
                }
                .secondaryGlassButtonStyle()
            }
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Crown Lock")
        .navigationDestination(item: $activeLock) { spec in
            LockGameView(spec: spec)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { today = .today() }
        }
    }

    private func campaign(rules: LockRules, cracked: Int) -> some View {
        VStack(spacing: 6) {
            Image(systemName: rules.tier.symbol)
                .font(.system(size: 34))
                .foregroundStyle(rules.tier.color)

            Text("Level \(rules.level)")
                .font(.title3.bold())
            Text("\(rules.tier.name) · \(rules.pinCount) pins")
                .font(.footnote)
                .foregroundStyle(.secondary)

            // The one primary action on this screen.
            Button("Crack it", systemImage: "lock.open") {
                activeLock = .make(level: rules.level)
            }
            .primaryGlassButtonStyle()
            .tint(rules.tier.color)

            Text("\(cracked) cracked")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
