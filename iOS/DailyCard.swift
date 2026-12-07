import SwiftUI

/// Today's daily lock, the streak, and the last seven days.
struct DailyCard: View {
    let record: DailyRecord?
    /// The rules today's daily will be played at, from your current level.
    let rules: LockRules
    let streak: Int
    let week: [(day: DayKey, done: Bool)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Label("Daily lock", systemImage: "calendar")
                    .font(.headline)
                Spacer()
                if streak > 0 {
                    Label("\(streak)", systemImage: "flame.fill")
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundStyle(.orange)
                        .accessibilityLabel("\(streak)-day streak")
                }
            }

            if let record {
                let flawless = record.strikes == 0 ? ", flawless" : ""
                Text("Cracked in \(formatSeconds(record.seconds)) at \(record.tier.name)\(flawless)")
                    .font(.subheadline)
                Text("A new lock unlocks tomorrow.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                Text("Today's lock is \(rules.tier.name): \(rules.summary).")
                    .font(.subheadline)
                Text("Play it on your Apple Watch. It gets harder as you level up.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 0) {
                ForEach(week, id: \.day) { entry in
                    VStack(spacing: 4) {
                        Image(systemName: entry.done ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(entry.done ? Color.orange : Color.secondary.opacity(0.5))
                        Text(weekday(entry.day))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(weekday(entry.day)), \(entry.done ? "cracked" : "not cracked")")
                }
            }
        }
        .padding()
        .background(.fill.tertiary, in: .rect(cornerRadius: 16))
    }

    private func weekday(_ day: DayKey) -> String {
        day.date()?.formatted(.dateTime.weekday(.abbreviated)) ?? ""
    }
}
