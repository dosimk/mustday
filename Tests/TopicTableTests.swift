import Foundation
import Testing

@Suite struct TopicTableTests {
    let columns = [
        TopicColumn(id: "project", title: "Project"), TopicColumn(id: "reading", title: "Reading"),
    ]

    let markdown = """
        # Notes

        | Day | Date | Reading | Project | Done |
        |---|---|---|---|---|
        | 1 | 02.03 Mon | chapter 1 | draft | [x] |
        | 2 | 03.03 Tue | - | layout | [ ] |

        | Project | 04.03 |
        |---|---|
        | other table | 1 |
        """

    @Test func markdownIsReadByHeaderAndDate() throws {
        let table = try #require(TopicTable(markdown, columns: columns))
        #expect(table.topics(number: 9, day: monday) == ["reading": "chapter 1", "project": "draft"])
        #expect(table.topics(number: 9, day: monday.adding(days: 1)) == ["project": "layout"])
        #expect(table.topics(number: 1, day: monday.adding(days: 2)).isEmpty)
    }

    @Test func cellsFromASpreadsheetGoInOrder() throws {
        let table = try #require(
            TopicTable("Project\tReading\r\ndraft\t\r\n\tchapter 2\r\n", columns: columns))
        #expect(table.topics(number: 1, day: monday) == ["project": "draft"])
        #expect(table.topics(number: 2, day: monday) == ["reading": "chapter 2"])
    }

    @Test func oneColumnIsEnough() throws {
        let table = try #require(TopicTable("project\ndraft\n\nlayout", columns: columns))
        #expect(table.topics(number: 3, day: monday) == ["project": "layout"])
    }

    @Test func isoDatesWork() throws {
        let table = try #require(TopicTable("Date\tProject\n2026-03-03\tlayout", columns: columns))
        #expect(table.topics(number: 1, day: monday).isEmpty)
        #expect(table.topics(number: 1, day: monday.adding(days: 1)) == ["project": "layout"])
    }

    @Test func textWithoutTheTitlesIsNotATable() {
        #expect(TopicTable("Name\tPrice\nTea\t3", columns: columns) == nil)
    }

    @Test func fillsThePlanAndKeepsOtherTopics() throws {
        var schedule = Schedule(dayTypes: [usual], plan: Plan(start: monday, length: 2))
        schedule.plan?[2].topics = ["reading": "chapter 5", "project": "old"]
        schedule.fillPlan(from: try #require(TopicTable(markdown, columns: columns)))
        #expect(schedule.plan?[1].topics == ["reading": "chapter 1", "project": "draft"])
        #expect(schedule.plan?[2].topics == ["reading": "chapter 5", "project": "layout"])
    }
}
