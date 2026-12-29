import Foundation
import Testing

@Suite struct CalendarDayTests {
    @Test func countsAcrossMonthsAndYears() {
        #expect(CalendarDay("2026-12-28")?.adding(days: 20) == CalendarDay("2027-01-17"))
        #expect(CalendarDay("2026-12-28")?.days(until: CalendarDay("2027-01-17")!) == 20)
    }

    @Test func isSavedAsText() throws {
        let data = try JSONEncoder().encode([monday])
        #expect(String(decoding: data, as: UTF8.self) == "[\"2026-03-02\"]")
        #expect(try JSONDecoder().decode([CalendarDay].self, from: data) == [monday])
    }

    @Test(arguments: ["", "2026-13-01", "02.03.2026", "2026-03"])
    func rejects(text: String) {
        #expect(CalendarDay(text) == nil)
    }

    @Test func todayDoesNotBreakTheStreak() {
        let days: Set = [monday, monday.adding(days: 1)]
        #expect(streak(of: days, today: monday.adding(days: 1)) == 2)
        #expect(streak(of: days, today: monday.adding(days: 2)) == 2)
        #expect(streak(of: days, today: monday.adding(days: 3)) == 0)
    }
}
