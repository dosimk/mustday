import Foundation

/// Decides when to remind about a block that waits for its start.
struct ReminderClock: Equatable, Sendable {
    private var last: Date
    private var count = 0

    init(now: Date) {
        last = now
    }

    /// The user did something or was just called, so count from this moment.
    mutating func restart(at now: Date) {
        self = ReminderClock(now: now)
    }

    /// True once for every reminder. `hour` is the current hour of the day.
    mutating func isDue(for timer: DayTimer, reminders: Reminders, hour: Int, at now: Date) -> Bool {
        guard isWaiting(timer, reminders: reminders, hour: hour) else { return false }
        let pause: Double = timer.needsPush ? 300 : 120
        guard now.timeIntervalSince(last) >= pause else { return false }
        last = now
        count += 1
        return true
    }

    private func isWaiting(_ timer: DayTimer, reminders: Reminders, hour: Int) -> Bool {
        if timer.needsPush {
            let isRightHour = hour >= reminders.fromHour && hour < reminders.toHour
            return isRightHour && (timer.status == .waiting || timer.status == .paused)
        }
        // Other blocks are optional: three reminders are enough.
        return timer.status == .waiting && count < 3
    }
}
