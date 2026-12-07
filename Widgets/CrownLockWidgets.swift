import SwiftUI
import WidgetKit

@main
struct CrownLockWidgets: WidgetBundle {
    var body: some Widget {
        StatusWidget()
    }
}

/// Level, tier, streak and today's daily. On the watch it's a complication;
/// on the iPhone a Home Screen and Lock Screen widget.
struct StatusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CrownLockStatus", provider: StatusProvider()) { entry in
            StatusWidgetView(entry: entry)
        }
        .configurationDisplayName("Crown Lock")
        .description("Your level, streak and today's daily lock.")
        .supportedFamilies(Self.families)
    }

    #if os(watchOS)
    private static let families: [WidgetFamily] = [
        .accessoryCircular, .accessoryRectangular, .accessoryInline, .accessoryCorner
    ]
    #else
    private static let families: [WidgetFamily] = [
        .systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline
    ]
    #endif
}

struct StatusEntry: TimelineEntry {
    let date: Date
    let summary: WidgetSummary
}

/// One entry for now and one for midnight, when the daily resets. The app
/// asks for a reload whenever progress changes.
struct StatusProvider: TimelineProvider {
    func placeholder(in context: Context) -> StatusEntry {
        StatusEntry(date: .now, summary: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (StatusEntry) -> Void) {
        completion(entry(at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StatusEntry>) -> Void) {
        let now = Date.now
        let midnight = Calendar.current.nextDate(after: now, matching: DateComponents(hour: 0, minute: 0),
                                                 matchingPolicy: .nextTime) ?? now.addingTimeInterval(3_600)
        completion(Timeline(entries: [entry(at: now), entry(at: midnight)], policy: .after(midnight)))
    }

    private func entry(at date: Date) -> StatusEntry {
        let progress = WidgetStore.load() ?? GameProgress()
        return StatusEntry(date: date, summary: WidgetSummary(progress: progress, today: DayKey(date: date)))
    }
}
