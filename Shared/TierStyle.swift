import SwiftUI

extension LockTier {
    var color: Color {
        switch self {
        case .brass: Color(red: 0.80, green: 0.62, blue: 0.29)
        case .copper: Color(red: 0.80, green: 0.45, blue: 0.27)
        case .bronze: Color(red: 0.70, green: 0.50, blue: 0.30)
        case .iron: Color(red: 0.55, green: 0.55, blue: 0.58)
        case .steel: Color(red: 0.62, green: 0.68, blue: 0.74)
        case .chrome: Color(red: 0.45, green: 0.75, blue: 0.80)
        case .titanium: Color(red: 0.45, green: 0.55, blue: 0.80)
        case .gold: Color(red: 0.95, green: 0.75, blue: 0.20)
        case .obsidian: Color(red: 0.60, green: 0.42, blue: 0.85)
        case .vault: Color(red: 0.85, green: 0.30, blue: 0.30)
        }
    }

    var symbol: String {
        switch self {
        case .brass: "lock"
        case .copper: "lock.fill"
        case .bronze: "lock.circle"
        case .iron: "lock.circle.fill"
        case .steel: "lock.shield"
        case .chrome: "lock.shield.fill"
        case .titanium: "lock.rectangle"
        case .gold: "lock.rectangle.stack"
        case .obsidian: "lock.square.stack"
        case .vault: "lock.square.stack.fill"
        }
    }
}

func formatSeconds(_ seconds: Double) -> String {
    let total = Int(seconds.rounded())
    return String(format: "%d:%02d", total / 60, total % 60)
}
