import Foundation

/// A calendar day as yyyymmdd, so both devices agree on "today's" lock.
struct DayKey: Codable, Hashable, Comparable, Sendable {
    let value: Int

    init(value: Int) { self.value = value }

    init(date: Date, calendar: Calendar = .current) {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        value = (parts.year ?? 0) * 10_000 + (parts.month ?? 0) * 100 + (parts.day ?? 0)
    }

    static func today() -> DayKey { DayKey(date: .now) }

    static func < (lhs: DayKey, rhs: DayKey) -> Bool { lhs.value < rhs.value }

    var year: Int { value / 10_000 }
    var month: Int { value / 100 % 100 }
    var day: Int { value % 100 }

    /// Days since 1970-01-01, counted on the calendar alone (no time zones),
    /// so the gap between two days is a plain subtraction.
    var ordinal: Int {
        let shiftedYear = month <= 2 ? year - 1 : year
        let era = (shiftedYear >= 0 ? shiftedYear : shiftedYear - 399) / 400
        let yearOfEra = shiftedYear - era * 400
        let monthIndex = (month + 9) % 12
        let dayOfYear = (153 * monthIndex + 2) / 5 + day - 1
        let dayOfEra = yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear
        return era * 146_097 + dayOfEra - 719_468
    }

    func date(calendar: Calendar = .current) -> Date? {
        calendar.date(from: DateComponents(year: year, month: month, day: day))
    }

    func adding(days: Int, calendar: Calendar = .current) -> DayKey? {
        guard let date = date(calendar: calendar),
              let moved = calendar.date(byAdding: .day, value: days, to: date) else { return nil }
        return DayKey(date: moved, calendar: calendar)
    }
}
