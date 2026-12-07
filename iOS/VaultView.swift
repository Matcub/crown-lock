import SwiftUI

/// Every lock you've cracked, grouped by tier, plus the next one waiting.
/// All cards here are content layer, so they use fills, not glass; the
/// navigation bar and tab bar supply the glass.
struct VaultView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    /// Refreshed when the app comes back, so the daily rolls over at midnight.
    @State private var today = DayKey.today()

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 12)]

    var body: some View {
        let progress = store.progress
        let records = progress.sortedRecords

        NavigationStack {
            ScrollView {
                DailyCard(record: progress.daily(for: today),
                          rules: .forLevel(progress.nextLevel),
                          streak: progress.dailyStreak(today: today),
                          week: progress.recentDays(7, today: today))
                    .padding(.horizontal)
                    .padding(.top, 8)

                if records.isEmpty {
                    ContentUnavailableView(
                        "The vault is empty",
                        systemImage: "lock.fill",
                        description: Text("Open Crown Lock on your Apple Watch and crack your first lock by feel.")
                    )
                    .padding(.top, 24)
                }

                LazyVStack(alignment: .leading, spacing: 24) {
                    ForEach(LockTier.allCases) { tier in
                        let tierRecords = records.filter { $0.tier == tier }
                        if !tierRecords.isEmpty {
                            section(tier: tier, records: tierRecords)
                        }
                    }
                    NextLockCard(nextLevel: progress.nextLevel)
                }
                .padding()
            }
            .navigationTitle("Vault")
            .toolbar {
                // A system toolbar item, so it gets Liquid Glass on its own.
                if let record = progress.daily(for: today) {
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: DailyShare.text(for: record, streak: progress.dailyStreak(today: today))) {
                            Label("Share today's daily", systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { today = .today() }
        }
    }

    private func section(tier: LockTier, records: [CrackRecord]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Label(tier.name, systemImage: tier.symbol)
                    .font(.headline)
                    .foregroundStyle(tier.color)
                Spacer()
                Text(tier.levelCount.map { "\(records.count) / \($0)" } ?? "\(records.count) · endless")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(records) { record in
                    LockCard(record: record)
                }
            }
        }
    }
}

#Preview {
    VaultView()
        .environment(ProgressStore.shared)
}
