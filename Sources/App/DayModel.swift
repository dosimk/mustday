import Foundation
import Observation

/// The state of the app. Views read it and call its actions, AppDelegate calls `tick` every second.
@MainActor
@Observable
final class DayModel {
    enum Signal {
        case timer(DayTimer.Event)
        case finalSeconds
        case bedtime
        case newDay
    }

    var schedule: Schedule {
        didSet { if schedule != oldValue { applySchedule() } }
    }
    private(set) var timer: DayTimer
    private(set) var plan: DayPlan
    private(set) var now: Date
    private(set) var scheduleError: String?
    private(set) var saveError: String?
    /// The big panel shows seconds, the small one only minutes.
    var isExpanded = false
    /// The big panel is pinned: clicks in other apps do not make it small.
    var staysOpen = false

    @ObservationIgnored var onSignal: (Signal) -> Void = { _ in }
    @ObservationIgnored var onChange: () -> Void = {}

    private var completeDays: Set<CalendarDay>
    @ObservationIgnored private var reminderClock: ReminderClock
    @ObservationIgnored private var lastSave: Date
    @ObservationIgnored private var fileDate: Date?
    @ObservationIgnored private var lastBedtime: CalendarDay?
    @ObservationIgnored private let storage: Storage?

    /// Without a storage nothing is saved. The README pictures are drawn this way.
    init(schedule: Schedule, storage: Storage?, now: Date = .now) {
        self.schedule = schedule
        self.storage = storage
        self.now = now
        completeDays = storage?.loadCompleteDays() ?? []
        reminderClock = ReminderClock(now: now)
        lastSave = now
        let plan = schedule.dayPlan(on: CalendarDay(now))
        self.plan = plan
        timer = DayTimer(plan)
        if var saved = storage?.loadTimer(), saved.day == plan.day {
            // The app was closed, so this time does not count.
            saved.pause(at: now)
            saved.update(plan.blocks, at: now)
            timer = saved
        }
        fileDate = storage?.scheduleDate
    }

    var streakDays: Int { streak(of: completeDays, today: CalendarDay(now)) }
    var startTimes: [Int] { blockStartTimes(plan.blocks, wakeUp: schedule.wakeUp) }

    // MARK: - Actions

    func start() { act { $0.start(at: $1) } }
    func pause() { act { $0.pause(at: $1) } }
    func addTenMinutes() { act { $0.add(minutes: 10, at: $1) } }
    func select(_ index: Int) { act { $0.select(index, at: $1) } }
    func markDone(_ index: Int) { act { $0.markDone(index, at: $1) } }
    func reopen(_ index: Int) { act { timer, _ in timer.reopen(index) } }

    func stepAway() {
        let minutes = schedule.reminders.awayMinutes
        act { $0.stepAway(minutes: minutes, at: $1) }
    }

    func finish(_ mark: DayTimer.Mark) {
        act { timer, now in _ = timer.finish(mark, at: now) }
    }

    func tick() {
        let date = Date.now
        reloadChangedFile()
        if startNewDay(at: date) { return }
        remindAboutBedtime(at: date)
        if let event = timer.tick(at: date) {
            now = date
            reminderClock.restart(at: date)
            save()
            onSignal(.timer(event))
        } else if isReminderDue(at: date) {
            onSignal(.timer(.blockReady))
        }
        if timer.finalSeconds(at: date) != nil { onSignal(.finalSeconds) }
        if needsRedraw(at: date) { now = date }
        if date.timeIntervalSince(lastSave) > 30, timer.status == .running { save() }
        onChange()
    }

    func save() {
        lastSave = .now
        if timer.isComplete {
            completeDays.insert(timer.day)
        } else {
            completeDays.remove(timer.day)
        }
        write {
            try $0.save(timer)
            try $0.save(completeDays)
        }
    }

    /// Goes to the middle of a day for the README pictures.
    func playSample(doneBlocks: Int, minutes: Int, from start: Date) {
        for _ in 0..<doneBlocks { _ = timer.finish(.done, at: start) }
        timer.start(at: start)
        now = start.addingTimeInterval(Double(minutes * 60))
        completeDays = Set((1...5).map { timer.day.adding(days: -$0) })
    }

    // MARK: - Private

    private func act(_ change: (inout DayTimer, Date) -> Void) {
        now = .now
        change(&timer, now)
        reminderClock.restart(at: now)
        save()
        onChange()
    }

    private func applySchedule() {
        write {
            if scheduleError != nil { try $0.setScheduleAside() }
            // A schedule that has just been read is not written back.
            if try $0.loadSchedule() != schedule { try $0.save(schedule) }
            scheduleError = nil
        }
        fileDate = storage?.scheduleDate
        updateToday()
    }

    /// The schedule can be edited in another program at any time.
    private func reloadChangedFile() {
        let date = storage?.scheduleDate
        if date == fileDate { return }
        fileDate = date
        do {
            let saved = try storage?.loadSchedule()
            scheduleError = nil
            if let saved { schedule = saved }
        } catch {
            scheduleError = String(localized: "Error in schedule.json: \(describe(error))")
        }
    }

    private func updateToday() {
        plan = schedule.dayPlan(on: timer.day)
        timer.update(plan.blocks, at: .now)
        save()
        onChange()
    }

    private func write(_ save: (Storage) throws -> Void) {
        guard let storage else { return }
        do {
            try save(storage)
            saveError = nil
        } catch {
            saveError = error.localizedDescription
        }
    }

    /// A running block is not interrupted at midnight.
    private func startNewDay(at date: Date) -> Bool {
        let today = CalendarDay(date)
        guard timer.day != today, timer.status != .running else { return false }
        now = date
        plan = schedule.dayPlan(on: today)
        timer = DayTimer(plan)
        reminderClock.restart(at: date)
        save()
        onSignal(.newDay)
        onChange()
        return true
    }

    private func isReminderDue(at date: Date) -> Bool {
        let hour = Calendar.current.component(.hour, from: date)
        return reminderClock.isDue(for: timer, reminders: schedule.reminders, hour: hour, at: date)
    }

    private func remindAboutBedtime(at date: Date) {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        let minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        let today = CalendarDay(date)
        guard schedule.reminders.bedtime == minutes, lastBedtime != today else { return }
        lastBedtime = today
        onSignal(.bedtime)
    }

    /// Redrawing every second costs power, so the small panel is redrawn once a minute.
    private func needsRedraw(at date: Date) -> Bool {
        if CalendarDay(now) != CalendarDay(date) { return true }
        if timer.status == .away { return minutesAway(at: now) != minutesAway(at: date) }
        guard timer.status == .running, let time = timer.time else { return false }
        if isExpanded || timer.finalSeconds(at: date) != nil { return true }
        return Int(time.left(at: now) / 60) != Int(time.left(at: date) / 60)
    }

    private func minutesAway(at date: Date) -> Int {
        minutesUp(timer.awayUntil?.timeIntervalSince(date) ?? 0)
    }
}
