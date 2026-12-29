import Foundation

let monday = CalendarDay(year: 2026, month: 3, day: 2)
let start = monday.date

func after(minutes: Double) -> Date {
    start.addingTimeInterval(minutes * 60)
}

let walk = Block(id: "walk", title: "Walk", kind: .life, minutes: 30, isMust: true)
let project = Block(
    id: "project", title: "Project", minutes: 60, breakAfter: 10, isMust: true, note: "Any task",
    hasTopic: true)
let mail = Block(id: "mail", title: "Mail", minutes: 20)
let lunch = Block(id: "lunch", title: "Lunch", kind: .rest, minutes: 40)
let reading = Block(id: "reading", title: "Reading", minutes: 30, hasTopic: true)

let usual = DayType(id: "usual", name: "Usual", blocks: [walk, project, mail, lunch, reading])
let short = DayType(id: "short", name: "Short", blocks: [walk, project])

func timer(_ blocks: [Block]) -> DayTimer {
    DayTimer(DayPlan(day: monday, blocks: blocks))
}

func minutesLeft(_ day: DayTimer, at now: Date) -> Double? {
    day.time.map { $0.left(at: now) / 60 }
}
