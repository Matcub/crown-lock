import SwiftUI

/// The next level to play on the watch. Levels never run out.
struct NextLockCard: View {
    let nextLevel: Int

    var body: some View {
        let rules = LockRules.forLevel(nextLevel)

        HStack(spacing: 14) {
            Image(systemName: "lock.fill")
                .font(.title)
                .foregroundStyle(rules.tier.color)
            VStack(alignment: .leading, spacing: 2) {
                Text("Next: Level \(nextLevel)")
                    .font(.headline)
                Text("\(rules.tier.name) · \(rules.summary)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "applewatch")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .padding()
        .background(.fill.tertiary, in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}
