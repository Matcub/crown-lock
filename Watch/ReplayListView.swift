import SwiftUI

/// Every cracked level, newest first. Replaying one plays a new combination
/// at the same difficulty and keeps your best time.
struct ReplayListView: View {
    @Environment(ProgressStore.self) private var store

    /// Navigating by value builds the lock only when you pick a level.
    private struct Replay: Hashable {
        let level: Int
    }

    var body: some View {
        let records = store.progress.sortedRecords.reversed()

        List(records) { record in
            NavigationLink(value: Replay(level: record.level)) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Level \(record.level)")
                        .font(.headline)
                    Text("\(record.tier.name) · best \(formatSeconds(record.seconds))")
                        .font(.caption2)
                        .foregroundStyle(record.tier.color)
                }
            }
            .accessibilityHint("Plays this level again with a new combination")
        }
        .navigationTitle("Replay")
        .navigationDestination(for: Replay.self) { replay in
            // A new combination, so replays aren't from memory.
            LockGameView(spec: .make(level: replay.level, attempt: .random(in: 1...999_999)))
        }
        .overlay {
            if store.progress.records.isEmpty {
                Text("Crack a level first, then come back to beat your time.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
    }
}
