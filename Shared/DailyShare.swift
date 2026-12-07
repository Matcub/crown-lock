import Foundation

/// The text you share after cracking the daily. Spoiler-free: it says how
/// you did, never the combination.
enum DailyShare {
    static func text(for record: DailyRecord, streak: Int) -> String {
        let date = record.day.date()?.formatted(.dateTime.month(.abbreviated).day()) ?? ""
        var lines = ["Crown Lock daily · \(date)"]
        let flawless = record.strikes == 0 ? " · flawless" : " · \(record.strikes) strike\(record.strikes == 1 ? "" : "s")"
        lines.append("🔓 \(record.tier.name) lock cracked in \(formatSeconds(record.seconds))\(flawless)")
        if streak > 1 {
            lines.append("🔥 \(streak)-day streak")
        }
        return lines.joined(separator: "\n")
    }
}
