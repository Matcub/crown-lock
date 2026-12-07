import SwiftUI

extension LockTier {
    var color: Color {
        let hex = hexColor
        return Color(red: Double((hex >> 16) & 0xFF) / 255,
                     green: Double((hex >> 8) & 0xFF) / 255,
                     blue: Double(hex & 0xFF) / 255)
    }

    /// The lock icon gets heavier every ten tiers.
    var symbol: String {
        Self.symbols[min((number - 1) / 10, Self.symbols.count - 1)]
    }

    private static let symbols = [
        "lock", "lock.fill", "lock.circle", "lock.circle.fill", "lock.shield",
        "lock.shield.fill", "lock.rectangle", "lock.rectangle.stack",
        "lock.square.stack", "lock.square.stack.fill",
    ]
}

func formatSeconds(_ seconds: Double) -> String {
    let total = Int(seconds.rounded())
    return String(format: "%d:%02d", total / 60, total % 60)
}
