import SwiftUI

/// Every cracked level, newest first. Replaying one plays a new combination
/// at the same difficulty and keeps your best time.
struct ReplayListView: View {
    @Environment(ProgressStore.self) private var store
    /// The lock being replayed. Built once on tap, so its combination stays
    /// put while you play.
    @State private var activeLock: LockSpec?

    var body: some View {
        let records = store.progress.sortedRecords.reversed()

        // This screen is pushed by a view-destination link, so a value link
        // here never found its destination and taps did nothing. Pushing
        // from state works the same way Home's locks do.
        List(records) { record in
            Button {
                // A new combination, so replays aren't from memory.
                activeLock = .make(level: record.level, attempt: .random(in: 1...999_999))
            } label: {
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
        .navigationDestination(item: $activeLock) { spec in
            LockGameView(spec: spec)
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
