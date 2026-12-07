import SwiftUI

struct HomeView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var activeLock: LockSpec?
    /// Refreshed when the app comes back, so the daily rolls over at midnight.
    @State private var today = DayKey.today()
    /// The tutorial opens by itself once, for someone who hasn't played.
    @AppStorage(TutorialState.offeredKey) private var tutorialOffered = false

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

                moreActions(level: level, achievements: progress.earnedAchievements.count,
                            canReplay: progress.crackedCount > 0)

                Toggle("Sounds", systemImage: "speaker.wave.2", isOn: soundBinding)
                    .padding(.horizontal, 4)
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
        .task {
            guard !tutorialOffered, !TutorialState.isDone, store.progress.highestLevel == 0 else { return }
            tutorialOffered = true
            activeLock = .tutorial()
        }
    }

    private var soundBinding: Binding<Bool> {
        Binding {
            store.settings.soundEnabled
        } set: { isOn in
            store.updateSettings { $0.soundEnabled = isOn }
        }
    }

    /// Secondary actions, grouped so their glass renders together.
    private func moreActions(level: Int, achievements: Int, canReplay: Bool) -> some View {
        GlassGroup(spacing: 4) {
            VStack(spacing: 6) {
                NavigationLink {
                    AchievementsListView()
                } label: {
                    Label("Achievements · \(achievements)", systemImage: "trophy.fill")
                }
                .secondaryGlassButtonStyle()

                Button("Practice", systemImage: "target") {
                    activeLock = .practice(playerLevel: level)
                }
                .secondaryGlassButtonStyle()

                if canReplay {
                    NavigationLink {
                        ReplayListView()
                    } label: {
                        Label("Replay", systemImage: "arrow.counterclockwise")
                    }
                    .secondaryGlassButtonStyle()
                }

                Button("How to play", systemImage: "questionmark.circle") {
                    activeLock = .tutorial()
                }
                .secondaryGlassButtonStyle()
            }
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
