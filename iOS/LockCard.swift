import SwiftUI

/// One cracked campaign lock in the vault grid.
struct LockCard: View {
    let record: CrackRecord

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "lock.open.fill")
                .font(.title2)
                .foregroundStyle(record.tier.color)
            Text("Level \(record.level)")
                .font(.subheadline.bold())
            Text(formatSeconds(record.seconds))
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
            if record.strikes == 0 {
                Text("Flawless")
                    .font(.caption2.bold())
                    .foregroundStyle(record.tier.color)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(record.tier.color.opacity(0.12), in: .rect(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }
}
