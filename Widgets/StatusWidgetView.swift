import SwiftUI
import WidgetKit

/// Widget content. Widgets are content, so no glass here: the system draws
/// the widget's own background and tints it in accented modes.
struct StatusWidgetView: View {
    let entry: StatusEntry
    @Environment(\.widgetFamily) private var family

    private var summary: WidgetSummary { entry.summary }

    var body: some View {
        content
            .containerBackground(for: .widget) { background }
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryCircular: circular
        case .accessoryRectangular: rectangular
        case .accessoryInline: inline
        #if os(watchOS)
        default: corner
        #else
        case .systemMedium: medium
        default: small
        #endif
        }
    }

    /// A light wash of the tier color on the Home Screen; accessory
    /// families draw their own background.
    @ViewBuilder
    private var background: some View {
        #if os(iOS)
        if family == .systemSmall || family == .systemMedium {
            summary.tier.color.opacity(0.15)
        } else {
            Color.clear
        }
        #else
        Color.clear
        #endif
    }

    // MARK: - Accessory (watch face and Lock Screen)

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Image(systemName: summary.dailyDone ? "lock.open.fill" : "lock.fill")
                    .font(.title3)
                    .widgetAccentable()
                Text("\(summary.streak)")
                    .font(.caption.bold().monospacedDigit())
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Crown Lock, \(summary.dailyLine)")
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 1) {
            Label("Level \(summary.level)", systemImage: summary.tier.symbol)
                .font(.headline)
                .widgetAccentable()
            Text(summary.tier.name)
                .font(.caption)
            Label(summary.dailyLine, systemImage: summary.dailyDone ? "checkmark.circle.fill" : "flame")
                .font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var inline: some View {
        Label(summary.dailyDone ? summary.dailyLine : "Level \(summary.level) · \(summary.dailyLine)",
              systemImage: "lock.fill")
    }

    #if os(watchOS)
    private var corner: some View {
        Image(systemName: summary.dailyDone ? "lock.open.fill" : "lock.fill")
            .font(.title2)
            .widgetAccentable()
            .widgetLabel {
                Text(summary.streak > 0 ? "\(summary.streak)-day streak" : "Level \(summary.level)")
            }
    }
    #endif

    // MARK: - Home Screen (iPhone)

    #if os(iOS)
    private var small: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: summary.tier.symbol)
                .font(.title2)
                .foregroundStyle(summary.tier.color)
            Spacer(minLength: 0)
            Text("Level \(summary.level)")
                .font(.title3.bold())
            Text(summary.tier.name)
                .font(.subheadline)
                .foregroundStyle(summary.tier.color)
            Label(summary.dailyLine, systemImage: summary.dailyDone ? "checkmark.circle.fill" : "flame.fill")
                .font(.caption)
                .foregroundStyle(summary.dailyDone ? Color.secondary : Color.orange)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var medium: some View {
        HStack(spacing: 16) {
            small
            VStack(alignment: .leading, spacing: 6) {
                Text("Next achievement")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    AchievementBadge(achievement: summary.nextAchievement, earned: false, size: 32)
                    Text(summary.nextAchievement.title)
                        .font(.subheadline.bold())
                        .lineLimit(2)
                }
                ProgressView(value: summary.achievementProgress)
                    .tint(summary.nextAchievement.color)
                Text(summary.nextAchievement.goal)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    #endif
}
