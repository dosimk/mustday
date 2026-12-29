import Foundation
import Testing

@Suite struct FormatTests {
    @Test(arguments: [(3900.0, "1:05:00"), (59.2, "1:00"), (5, "0:05")])
    func clock(seconds: Double, text: String) {
        #expect(formatClock(seconds) == text)
    }

    @Test func timeOfDayGoesPastMidnight() {
        #expect(formatTimeOfDay(545) == "09:05")
        #expect(formatTimeOfDay(1450) == "00:10")
    }

    @Test func lastMinuteIsStillAMinute() {
        #expect(minutesUp(61) == 2)
        #expect(minutesUp(1) == 1)
        #expect(minutesUp(-5) == 0)
    }

    @Test func minutesFollowTheLocale() {
        #expect(formatMinutes(90, locale: Locale(identifier: "ru_RU")).contains("30 мин"))
        #expect(formatMinutes(20, locale: Locale(identifier: "en_US")) == "20 min")
    }
}
