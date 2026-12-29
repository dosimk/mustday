import Foundation

let monday = CalendarDay(year: 2026, month: 3, day: 2)
let start = monday.date

func after(minutes: Double) -> Date {
    start.addingTimeInterval(minutes * 60)
}
