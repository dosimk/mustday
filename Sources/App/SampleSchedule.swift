import Foundation

extension Schedule {
    /// The first schedule of a new user, in the language of the interface.
    static var sample: Schedule {
        let blocks = [
            Block(
                title: String(localized: "Walk"), kind: .life, minutes: 30, isMust: true,
                note: String(localized: "Back home? Press “Done”")),
            Block(title: String(localized: "Exercise"), kind: .life, minutes: 15),
            Block(
                title: String(localized: "Main task"), minutes: 90, breakAfter: 15, isMust: true,
                note: String(localized: "One task, no mail and no chats")),
            Block(title: String(localized: "Mail and calls"), minutes: 30),
            Block(title: String(localized: "Lunch"), kind: .rest, minutes: 45),
            Block(title: String(localized: "Second task"), minutes: 60, breakAfter: 10),
            Block(title: String(localized: "Reading"), minutes: 30),
            Block(title: String(localized: "Plan for tomorrow"), minutes: 15, isMust: true),
        ]
        return Schedule(dayTypes: [DayType(name: String(localized: "Usual day"), blocks: blocks)])
    }
}

extension Schedule {
    /// The sample with a plan, for the README pictures.
    static var samplePlan: Schedule {
        var schedule = Schedule.sample
        for index in [2, 6] { schedule.dayTypes[0].blocks[index].hasTopic = true }
        var shortDay = schedule.dayTypes[0]
        shortDay.id = "short"
        shortDay.name = String(localized: "Short day")
        shortDay.blocks.removeSubrange(3...5)
        schedule.dayTypes.append(shortDay)

        let task = schedule.dayTypes[0].blocks[2].id
        let reading = schedule.dayTypes[0].blocks[6].id
        let topics = [
            (String(localized: "Outline"), String(localized: "Chapter 1")),
            (String(localized: "First draft"), String(localized: "Chapter 2")),
            (String(localized: "Examples"), String(localized: "Chapter 3")),
            (String(localized: "Pictures"), String(localized: "Chapter 4")),
            (String(localized: "Review"), String(localized: "Repeat the hard parts")),
        ]
        var plan = Plan(start: CalendarDay(year: 2026, month: 3, day: 2), length: 21)
        for (index, topic) in topics.enumerated() {
            plan[index + 1].topics = [task: topic.0, reading: topic.1]
        }
        plan[4].dayTypeID = shortDay.id
        schedule.plan = plan
        return schedule
    }
}
