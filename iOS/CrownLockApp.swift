import SwiftUI

@main
struct CrownLockApp: App {
    @State private var store = ProgressStore.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Vault", systemImage: "square.grid.2x2.fill") {
                    VaultView()
                }
                Tab("Stats", systemImage: "chart.bar.fill") {
                    StatsView()
                }
                Tab("Settings", systemImage: "gearshape.fill") {
                    SettingsView()
                }
            }
            .environment(store)
            .sheet(item: $store.pendingCelebration) { batch in
                CelebrationView(batch: batch)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // Picks up iCloud changes and rolls reminders over to the new day.
            if phase == .active { store.refresh() }
        }
    }
}
