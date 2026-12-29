import Foundation
import Testing

@Suite struct DayPlanTests {
    var schedule: Schedule {
        var plan = Plan(start: monday, length: 3)
        plan[1].topics = ["project": "Draft"]
        plan[2].dayTypeID = "short"
        return Schedule(dayTypes: [usual, short], plan: plan)
    }

    @Test func topicReplacesTheNote() {
        let day = schedule.dayPlan(on: monday)
        #expect(day.number == 1 && day.total == 3)
        #expect(day.blocks[1].note == "Draft")
        #expect(day.blocks[4].note == "")
    }

    @Test func dayWithoutTopicKeepsTheNote() {
        let day = schedule.dayPlan(on: monday.adding(days: 1))
        #expect(day.blocks.map(\.id) == ["walk", "project"])
        #expect(day.blocks[1].note == "Any task")
    }

    @Test func outsideThePlanIsAUsualDay() {
        for shift in [-1, 3] {
            let day = schedule.dayPlan(on: monday.adding(days: shift))
            #expect(day.number == nil && day.blocks == usual.blocks)
        }
    }

    @Test func deletedDayTypeFallsBackToTheUsualOne() {
        var schedule = schedule
        schedule.dayTypes.removeLast()
        #expect(schedule.dayPlan(on: monday.adding(days: 1)).blocks.count == 5)
    }

    @Test func shorterPlanKeepsItsTopics() {
        var plan = Plan(start: monday, length: 3)
        plan[3].topics = ["project": "Review"]
        plan.length = 1
        #expect(plan.number(of: monday.adding(days: 2)) == nil)
        plan.length = 3
        #expect(plan[3].topics == ["project": "Review"])
    }

    @Test func columnsAreSharedByDayTypes() {
        #expect(schedule.topicColumns.map(\.id) == ["project", "reading"])
    }

    @Test func breaksMoveTheNextBlocks() {
        let times = blockStartTimes([walk, project, mail], wakeUp: 420).map(formatTimeOfDay)
        #expect(times == ["07:00", "07:30", "08:40", "09:00"])
    }

    @Test func scheduleSurvivesSaving() throws {
        let data = try JSONEncoder().encode(schedule)
        #expect(try JSONDecoder().decode(Schedule.self, from: data) == schedule)
    }

    @Test func windowNumbersFromTheFileAreLimited() {
        let wrong = Window(transparencyPercent: 300, visibleBlocks: -1)
        #expect(wrong.limited == Window(transparencyPercent: 80, visibleBlocks: 3))
        #expect(Window().limited == Window())
    }
}
