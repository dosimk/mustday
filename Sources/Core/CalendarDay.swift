import Foundation

/// A day without a time, stored as "2026-03-02".
struct CalendarDay: Hashable, Comparable, Sendable {
    let year: Int
    let month: Int
    let day: Int

    private static let calendar = Calendar(identifier: .gregorian)

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    init(_ date: Date) {
        let parts = Self.calendar.dateComponents([.year, .month, .day], from: date)
        year = parts.year ?? 0
        month = parts.month ?? 0
        day = parts.day ?? 0
    }

    init?(_ text: String) {
        let parts = text.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1...12).contains(parts[1]), (1...31).contains(parts[2]) else { return nil }
        year = parts[0]
        month = parts[1]
        day = parts[2]
    }

    var text: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// Noon exists on every day, midnight does not where clocks change at midnight.
    var date: Date {
        let parts = DateComponents(year: year, month: month, day: day, hour: 12)
        return Self.calendar.date(from: parts) ?? .distantPast
    }

    func adding(days: Int) -> CalendarDay {
        CalendarDay(Self.calendar.date(byAdding: .day, value: days, to: date) ?? date)
    }

    func days(until other: CalendarDay) -> Int {
        Self.calendar.dateComponents([.day], from: date, to: other.date).day ?? 0
    }

    static func < (left: CalendarDay, right: CalendarDay) -> Bool {
        (left.year, left.month, left.day) < (right.year, right.month, right.day)
    }
}

extension CalendarDay: Codable {
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        guard let day = CalendarDay(text) else {
            throw DecodingError.dataCorruptedError(
                in: container, debugDescription: "\"\(text)\" is not a date like 2026-03-02")
        }
        self = day
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(text)
    }
}

/// How many days in a row are complete. Today does not break the streak while it is not over.
func streak(of completeDays: Set<CalendarDay>, today: CalendarDay) -> Int {
    var day = completeDays.contains(today) ? today : today.adding(days: -1)
    var count = 0
    while completeDays.contains(day) {
        count += 1
        day = day.adding(days: -1)
    }
    return count
}
