import Foundation
import Testing
@testable import CrownLock

struct DayKeyTests {
    private let calendar = Calendar(identifier: .gregorian)

    @Test func splitsIntoParts() {
        let day = DayKey(value: 2026_12_07)
        #expect(day.year == 2026)
        #expect(day.month == 12)
        #expect(day.day == 7)
    }

    @Test func addingCrossesMonthsAndYears() {
        #expect(DayKey(value: 2026_12_31).adding(days: 1, calendar: calendar)?.value == 2027_01_01)
        #expect(DayKey(value: 2027_03_01).adding(days: -1, calendar: calendar)?.value == 2027_02_28)
    }

    @Test func roundTripsThroughDate() throws {
        let day = DayKey(value: 2028_02_29)
        let date = try #require(day.date(calendar: calendar))
        #expect(DayKey(date: date, calendar: calendar) == day)
    }
}

struct DayKeyOrdinalTests {
    @Test func ordinalCountsDaysSince1970() {
        #expect(DayKey(value: 1970_01_01).ordinal == 0)
        #expect(DayKey(value: 2000_03_01).ordinal - DayKey(value: 2000_02_28).ordinal == 2)
        #expect(DayKey(value: 2027_01_01).ordinal - DayKey(value: 2026_12_31).ordinal == 1)
        #expect(DayKey(value: 2025_01_01).ordinal - DayKey(value: 2024_01_01).ordinal == 366)
    }
}
