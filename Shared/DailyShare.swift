import Foundation

/// The text you share after cracking the daily. Spoiler-free: it says how
/// you did, never the combination.
enum DailyShare {
    static func text(for record: DailyRecord, streak: Int) -> String {
        let date = record.day.date()?.formatted(.dateTime.month(.abbreviated).day()) ?? ""
        var lines = ["Crown Lock daily · \(date)"]
        let strikes = record.strikes == 1 ? "1 strike" : "\(record.strikes) strikes"
        let result = record.strikes == 0 ? "flawless" : strikes
        lines.append("🔓 \(record.tier.name) lock cracked in \(formatSeconds(record.seconds)) · \(result)")
        if streak > 1 {
            lines.append("🔥 \(streak)-day streak")
        }
        return lines.joined(separator: "\n")
    }
}
