import Foundation

/// Everything the user sets up in the editor. It is saved as one JSON file.
struct Schedule: Codable, Equatable, Sendable {
    /// Minutes from midnight. The start times in the list are counted from it.
    var wakeUp = 7 * 60
    /// The first one is used on every day that the plan does not change.
    var dayTypes: [DayType]
    var plan: Plan?
    var reminders = Reminders()
    var window = Window()
}

struct DayType: Codable, Equatable, Identifiable, Sendable {
    var id = UUID().uuidString
    var name: String
    var blocks: [Block]
}

struct Block: Codable, Equatable, Identifiable, Sendable {
    enum Kind: String, Codable, CaseIterable, Sendable {
        case work
        /// A walk or sport: waits for the start button like work, but is not counted as work.
        case life
        /// Lunch or a long break: starts by itself.
        case rest
    }

    /// Copies of a block in other day types keep the id, so they share topics and today's marks.
    var id = UUID().uuidString
    var title: String
    var kind = Kind.work
    var minutes = 30
    /// A short break that starts by itself when the block is done.
    var breakAfter = 0
    /// Has to be done today: it can be postponed but not skipped.
    var isMust = false
    var note = ""
    /// The note comes from the plan and is different every day.
    var hasTopic = false
}

struct Reminders: Codable, Equatable, Sendable {
    /// Must-do blocks are repeated every 5 minutes between these hours.
    var fromHour = 8
    var toHour = 22
    /// Minutes from midnight, nil turns the reminder off.
    var bedtime: Int? = 23 * 60
    var awayMinutes = 30
}

/// How the window on top of other apps looks.
struct Window: Codable, Equatable, Sendable {
    /// With nothing behind it the text would be impossible to read.
    static let transparencyRange = 0...80
    static let blocksRange = 3...20

    var transparencyPercent = 20
    /// How many blocks the big window shows without scrolling.
    var visibleBlocks = 7

    /// The file can be edited by hand, so the numbers can be too big.
    var limited: Window {
        var window = self
        window.transparencyPercent = min(max(transparencyPercent, 0), Self.transparencyRange.upperBound)
        window.visibleBlocks = min(
            max(visibleBlocks, Self.blocksRange.lowerBound), Self.blocksRange.upperBound)
        return window
    }
}

/// A period with its own topics, for example three weeks before an exam.
struct Plan: Codable, Equatable, Sendable {
    struct Day: Codable, Equatable, Sendable {
        /// nil means the usual day.
        var dayTypeID: String?
        /// Block id -> topic.
        var topics: [String: String] = [:]
    }

    var start: CalendarDay
    var length: Int
    /// Days past `length` are kept, so a wrong end date does not delete topics.
    var days: [Day] = []

    var end: CalendarDay { start.adding(days: length - 1) }

    /// 1 for the first day, nil outside the plan.
    func number(of day: CalendarDay) -> Int? {
        let number = start.days(until: day) + 1
        return (1...max(1, length)).contains(number) ? number : nil
    }

    subscript(number: Int) -> Day {
        get { days.indices.contains(number - 1) ? days[number - 1] : Day() }
        set {
            while days.count < number { days.append(Day()) }
            days[number - 1] = newValue
        }
    }
}

/// A block whose note is set in the plan. It is a column of the topic table.
struct TopicColumn: Equatable, Identifiable, Sendable {
    let id: String
    let title: String
}

extension Schedule {
    var topicColumns: [TopicColumn] {
        var columns: [TopicColumn] = []
        for block in dayTypes.flatMap(\.blocks) where block.hasTopic {
            if !columns.contains(where: { $0.id == block.id }) {
                columns.append(TopicColumn(id: block.id, title: block.title))
            }
        }
        return columns
    }

    /// Copies the topics of a table into the plan.
    mutating func fillPlan(from table: TopicTable) {
        guard var plan else { return }
        for number in 1...max(1, plan.length) {
            let topics = table.topics(number: number, day: plan.start.adding(days: number - 1))
            plan[number].topics.merge(topics) { _, new in new }
        }
        self.plan = plan
    }
}
