import SwiftUI

extension Achievement {
    /// Level badges take their tier's color; streak badges are flame orange.
    var color: Color {
        switch kind {
        case .level: LockTier.forLevel(threshold).color
        case .streak: .orange
        }
    }
}

/// A round badge for an achievement: tinted when earned, grey when not.
struct AchievementBadge: View {
    let achievement: Achievement
    var earned = true
    var size: CGFloat = 44

    var body: some View {
        let tint = earned ? achievement.color : Color.gray

        Image(systemName: earned ? achievement.symbol : "lock.fill")
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.18), in: .circle)
            .overlay {
                Circle().strokeBorder(tint.opacity(0.6), lineWidth: size > 30 ? 2 : 1)
            }
            .accessibilityHidden(true)
    }
}
