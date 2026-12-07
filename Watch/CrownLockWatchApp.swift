import SwiftUI

@main
struct CrownLockWatchApp: App {
    @State private var store = ProgressStore.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
            }
            .environment(store)
        }
        .onChange(of: scenePhase) { _, phase in
            // Rolls reminders over to the new day.
            if phase == .active { store.refresh() }
        }
    }
}
