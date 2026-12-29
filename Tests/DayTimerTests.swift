import Foundation
import Testing

@Suite struct DayTimerTests {
    @Test func blockWaitsForTheStart() {
        var day = timer(usual.blocks)
        #expect(day.tick(at: after(minutes: 500)) == nil)
        #expect(day.status == .waiting)
    }

    @Test func pauseKeepsTheTime() {
        var day = timer([project])
        day.start(at: start)
        day.pause(at: after(minutes: 10))
        #expect(day.status == .paused)
        #expect(minutesLeft(day, at: after(minutes: 300)) == 50)
    }

    @Test func moreTimeMovesTheEnd() {
        var day = timer([project])
        day.start(at: start)
        day.add(minutes: 10, at: after(minutes: 5))
        #expect(minutesLeft(day, at: after(minutes: 5)) == 65)
        #expect(day.tick(at: after(minutes: 69)) == nil)
        #expect(day.tick(at: after(minutes: 70)) == .dayFinished)
    }

    @Test func lastSecondsAreCounted() {
        var day = timer([walk])
        day.start(at: start)
        #expect(day.finalSeconds(at: after(minutes: 29.4)) == nil)
        #expect(day.finalSeconds(at: after(minutes: 29.5)) == 30)
        #expect(day.finalSeconds(at: after(minutes: 30)) == nil)
    }

    @Test func shortBreakStartsByItself() {
        var day = timer([project, mail])
        day.start(at: start)
        #expect(day.tick(at: after(minutes: 60)) == .restStarted)
        #expect(day.isRest && day.status == .running)
        #expect(day.current?.id == "mail")
        #expect(day.tick(at: after(minutes: 70)) == .blockReady)
        #expect(!day.isRest && day.status == .waiting)
    }

    @Test func skippedBlockHasNoBreak() {
        var day = timer([project, mail])
        #expect(day.finish(.skipped, at: start) == .blockReady)
        #expect(day.shortBreak == nil && day.current?.id == "mail")
    }

    @Test func lunchStartsByItself() {
        var day = timer([mail, lunch])
        #expect(day.finish(.done, at: start) == .restStarted)
        #expect(day.current?.id == "lunch" && day.status == .running)
    }

    @Test func steppingAwayCallsBackOnce() {
        var day = timer([project])
        day.start(at: start)
        day.stepAway(minutes: 30, at: after(minutes: 10))
        #expect(day.status == .away)
        #expect(day.tick(at: after(minutes: 39)) == nil)
        #expect(day.tick(at: after(minutes: 40)) == .blockReady)
        #expect(day.tick(at: after(minutes: 41)) == nil)
        #expect(minutesLeft(day, at: after(minutes: 41)) == 50)
    }

    @Test func selectingAnotherBlockKeepsTheTime() {
        var day = timer([project, mail, reading])
        day.start(at: start)
        day.select(2, at: after(minutes: 20))
        #expect(day.current?.id == "reading" && day.status == .waiting)
        day.select(0, at: after(minutes: 25))
        #expect(day.status == .paused)
        #expect(minutesLeft(day, at: after(minutes: 25)) == 40)
    }

    @Test func selectingTheCurrentOrADoneBlockChangesNothing() {
        var day = timer([walk, mail])
        _ = day.finish(.done, at: start)
        day.start(at: start)
        let before = day
        day.select(0, at: after(minutes: 1))
        day.select(1, at: after(minutes: 1))
        #expect(day == before)
    }

    @Test func postponedMustBlocksComeBackInTurn() {
        var day = timer([walk, project, mail])
        _ = day.finish(.skipped, at: start)
        _ = day.finish(.skipped, at: start)
        _ = day.finish(.done, at: start)
        #expect(day.current?.id == "walk")
        _ = day.finish(.skipped, at: start)
        #expect(day.current?.id == "project")
        _ = day.finish(.skipped, at: start)
        #expect(day.current?.id == "walk")
        #expect(day.mustDone == 0 && !day.isComplete)
    }

    @Test func dayEndsWhenMustBlocksAreDone() {
        var day = timer([walk, mail])
        _ = day.finish(.done, at: start)
        #expect(day.finish(.skipped, at: start) == .dayFinished)
        #expect(day.status == .finished && day.isComplete)
    }

    @Test func doneCanBeTakenBack() {
        var day = timer([walk])
        _ = day.finish(.done, at: start)
        day.reopen(0)
        #expect(day.current?.id == "walk" && day.status == .waiting && day.mustDone == 0)
    }

    @Test func markingAnotherBlockDoneDoesNotTouchTheTimer() {
        var day = timer([project, mail, reading])
        day.start(at: start)
        day.markDone(1, at: after(minutes: 5))
        #expect(day.status == .running && day.current?.id == "project")
        _ = day.finish(.done, at: after(minutes: 6))
        #expect(day.current?.id == "reading")
    }

    @Test func pushIsNeededUntilTheFirstWork() {
        var day = timer([mail, reading])
        #expect(day.needsPush)
        _ = day.finish(.done, at: start)
        #expect(!day.needsPush)
    }
}

@Suite struct EditedDayTests {
    @Test func marksAndTimeStay() {
        var day = timer([walk, project, mail])
        _ = day.finish(.done, at: start)
        day.start(at: start)
        var longer = project
        longer.minutes = 90
        longer.title = "Big project"
        day.update([lunch, longer, walk], at: after(minutes: 10))
        #expect(day.current?.title == "Big project" && day.status == .running)
        #expect(minutesLeft(day, at: after(minutes: 10)) == 80)
        #expect(day.items.map(\.mark) == [.todo, .todo, .done])
    }

    @Test func deletedCurrentBlockGivesWayToTheNext() {
        var day = timer([walk, project, mail])
        _ = day.finish(.done, at: start)
        day.update([walk, mail], at: start)
        #expect(day.current?.id == "mail")
    }

    @Test func shorterBlockKeepsAMinute() {
        var day = timer([project])
        day.start(at: start)
        var shorter = project
        shorter.minutes = 10
        day.update([shorter], at: after(minutes: 30))
        #expect(minutesLeft(day, at: after(minutes: 30)) == 1)
    }

    @Test func emptyDayStartsWithTheFirstBlock() {
        var day = timer([])
        #expect(day.status == .finished)
        day.update([walk], at: start)
        #expect(day.current?.id == "walk")
    }

    @Test func daySurvivesSaving() throws {
        var day = timer(usual.blocks)
        day.start(at: start)
        let copy = try JSONDecoder().decode(DayTimer.self, from: JSONEncoder().encode(day))
        #expect(copy == day)
    }
}
