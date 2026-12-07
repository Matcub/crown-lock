import Charts
import SwiftUI

/// Crack times for recent levels and dailies. Content layer: plain charts,
/// no glass. Swift Charts adds Audio Graphs for VoiceOver on its own.
struct ProgressCharts: View {
    let progress: GameProgress
    var today = DayKey.today()

    private static let levelCount = 30
    private static let dayCount = 14

    var body: some View {
        let levels = Array(progress.sortedRecords.suffix(Self.levelCount))
        let dailies = recentDailies

        Section {
            if levels.count < 2 {
                Text("Crack a couple of levels to see your times here.")
                    .foregroundStyle(.secondary)
            } else {
                Chart(levels) { record in
                    BarMark(x: .value("Level", record.level),
                            y: .value("Seconds", record.seconds))
                        .foregroundStyle(record.tier.color)
                        .accessibilityLabel("Level \(record.level)")
                        .accessibilityValue(formatSeconds(record.seconds))
                }
                .chartYAxis { secondsAxis }
                .chartXAxisLabel("Level")
                .frame(height: 180)
            }
        } header: {
            Text("Crack times · last \(min(levels.count, Self.levelCount)) levels")
        }

        Section {
            if dailies.isEmpty {
                Text("Your daily times from the last two weeks show up here.")
                    .foregroundStyle(.secondary)
            } else {
                Chart(dailies) { record in
                    if let date = record.day.date() {
                        LineMark(x: .value("Day", date, unit: .day), y: .value("Seconds", record.seconds))
                            .foregroundStyle(.orange)
                        PointMark(x: .value("Day", date, unit: .day), y: .value("Seconds", record.seconds))
                            .foregroundStyle(.orange)
                            .accessibilityLabel(date.formatted(.dateTime.weekday(.wide).day()))
                            .accessibilityValue(formatSeconds(record.seconds))
                    }
                }
                .chartYAxis { secondsAxis }
                .frame(height: 160)
            }
        } header: {
            Text("Daily times · last \(Self.dayCount) days")
        }
    }

    private var recentDailies: [DailyRecord] {
        let first = today.adding(days: -(Self.dayCount - 1)) ?? today
        return progress.dailies.values
            .filter { $0.day >= first && $0.day <= today }
            .sorted { $0.day < $1.day }
    }

    private var secondsAxis: some AxisContent {
        AxisMarks { value in
            AxisGridLine()
            AxisValueLabel {
                if let seconds = value.as(Double.self) {
                    Text(formatSeconds(seconds))
                }
            }
        }
    }
}
