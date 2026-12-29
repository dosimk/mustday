import Foundation

/// What one calendar day looks like: the schedule with the topics of that day.
struct DayPlan: Equatable, Sendable {
    var day: CalendarDay
    var blocks: [Block]
    /// "Day 2 of 21", nil outside the plan.
    var number: Int?
    var total: Int?
}

extension Schedule {
    func dayPlan(on day: CalendarDay) -> DayPlan {
        let usual = dayTypes.first?.blocks ?? []
        guard let plan, let number = plan.number(of: day) else {
            return DayPlan(day: day, blocks: usual)
        }
        let planned = plan[number]
        let dayType = dayTypes.first { $0.id == planned.dayTypeID }
        let blocks = (dayType?.blocks ?? usual).map { block in
            guard block.hasTopic, let topic = planned.topics[block.id], !topic.isEmpty else { return block }
            var block = block
            block.note = topic
            return block
        }
        return DayPlan(day: day, blocks: blocks, number: number, total: plan.length)
    }
}

/// Start of every block in minutes from midnight, and the end of the day as the last element.
func blockStartTimes(_ blocks: [Block], wakeUp: Int) -> [Int] {
    var times = [wakeUp]
    for block in blocks {
        times.append(times[times.count - 1] + block.minutes + block.breakAfter)
    }
    return times
}
