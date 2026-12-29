import Foundation
import Testing

@Suite struct ReminderClockTests {
    let reminders = Reminders()

    private func isDue(_ clock: inout ReminderClock, _ day: DayTimer, hour: Int = 12, minute: Double) -> Bool
    {
        clock.isDue(for: day, reminders: reminders, hour: hour, at: after(minutes: minute))
    }

    @Test func mustBlockIsRepeatedEveryFiveMinutes() {
        var clock = ReminderClock(now: start)
        let day = timer([walk])
        #expect(!isDue(&clock, day, minute: 4))
        #expect(isDue(&clock, day, minute: 5))
        #expect(!isDue(&clock, day, minute: 9))
        #expect(isDue(&clock, day, minute: 10))
    }

    @Test(arguments: [7, 22]) func nightIsQuiet(hour: Int) {
        var clock = ReminderClock(now: start)
        #expect(!isDue(&clock, timer([walk]), hour: hour, minute: 60))
    }

    @Test func otherBlocksRemindThreeTimes() {
        var clock = ReminderClock(now: start)
        var day = timer([project, mail])
        _ = day.finish(.done, at: start)
        _ = day.finish(.done, at: start)
        let count = (1...30).count { isDue(&clock, day, minute: Double($0)) }
        #expect(count == 3)
    }

    @Test func runningBlockIsLeftAlone() {
        var clock = ReminderClock(now: start)
        var day = timer([walk])
        day.start(at: start)
        #expect(!isDue(&clock, day, minute: 20))
    }
}
