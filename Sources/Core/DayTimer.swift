import Foundation

/// Goes through the blocks of one day. It never looks at the clock itself, the time is always passed in.
struct DayTimer: Codable, Equatable, Sendable {
    enum Mark: String, Codable, Sendable { case todo, done, skipped }
    enum Status: Equatable, Sendable { case waiting, running, paused, away, finished }
    enum Event: Equatable, Sendable { case restStarted, blockReady, dayFinished }

    struct Item: Codable, Equatable, Sendable {
        var block: Block
        var mark = Mark.todo
        var time: Countdown

        init(_ block: Block) {
            self.block = block
            time = Countdown(minutes: block.minutes)
        }
    }

    let day: CalendarDay
    private(set) var items: [Item]
    /// The current block, or the next one during a short break. nil when the day is over.
    private(set) var index: Int?
    private(set) var shortBreak: Countdown?
    private(set) var awayUntil: Date?

    init(_ plan: DayPlan) {
        day = plan.day
        items = plan.blocks.map(Item.init)
        index = items.isEmpty ? nil : 0
    }

    // MARK: - State

    var current: Block? { index.map { items[$0].block } }
    var time: Countdown? { shortBreak ?? index.map { items[$0].time } }

    var status: Status {
        guard let time else { return .finished }
        if awayUntil != nil { return .away }
        if time.isRunning { return .running }
        return time.isStarted ? .paused : .waiting
    }

    var isRest: Bool { shortBreak != nil || current?.kind == .rest }
    var mustTotal: Int { items.count { $0.block.isMust } }
    var mustDone: Int { items.count { $0.block.isMust && $0.mark == .done } }
    var isComplete: Bool { mustTotal > 0 && mustDone == mustTotal }

    /// Must-do blocks and everything before the first finished work block need a push to start.
    var needsPush: Bool {
        guard let current, !isRest else { return false }
        return current.isMust || !items.contains { $0.block.kind == .work && $0.mark == .done }
    }

    /// Seconds from 30 to 1 at the end of a block, otherwise nil.
    func finalSeconds(at now: Date) -> Int? {
        guard status == .running, let left = time?.left(at: now), left > 0, left <= 30 else { return nil }
        return Int(left.rounded(.up))
    }

    // MARK: - Actions

    mutating func start(at now: Date) {
        awayUntil = nil
        changeTime { $0.start(at: now) }
    }

    mutating func pause(at now: Date) {
        changeTime { $0.pause(at: now) }
    }

    mutating func add(minutes: Int, at now: Date) {
        changeTime { $0.add(minutes: minutes, at: now) }
    }

    mutating func stepAway(minutes: Int, at now: Date) {
        guard index != nil else { return }
        pause(at: now)
        awayUntil = now.addingTimeInterval(Double(minutes * 60))
    }

    /// Closes the current block or break and moves on.
    mutating func finish(_ mark: Mark, at now: Date) -> Event {
        guard let index else { return .dayFinished }
        awayUntil = nil
        if shortBreak != nil {
            shortBreak = nil
            return arrive(at: now)
        }
        items[index].time.pause(at: now)
        items[index].mark = mark
        self.index = nextIndex(after: index)
        guard self.index != nil else { return .dayFinished }
        let breakMinutes = items[index].block.breakAfter
        if mark == .done, breakMinutes > 0 {
            var time = Countdown(minutes: breakMinutes)
            time.start(at: now)
            shortBreak = time
            return .restStarted
        }
        return arrive(at: now)
    }

    /// Switches to another block. The one left behind keeps its time.
    mutating func select(_ newIndex: Int, at now: Date) {
        guard items.indices.contains(newIndex), items[newIndex].mark != .done else { return }
        if newIndex == index, shortBreak == nil { return }
        if shortBreak == nil { pause(at: now) }
        shortBreak = nil
        awayUntil = nil
        index = newIndex
        items[newIndex].mark = .todo
    }

    /// For a block that was done without the timer.
    mutating func markDone(_ doneIndex: Int, at now: Date) {
        guard items.indices.contains(doneIndex) else { return }
        if doneIndex != index {
            items[doneIndex].mark = .done
            return
        }
        // During a break the next block has not started, so the break goes on before the block after it.
        items[doneIndex].time.pause(at: now)
        items[doneIndex].mark = .done
        index = nextIndex(after: doneIndex)
        if index == nil { shortBreak = nil }
        if shortBreak == nil { awayUntil = nil }
    }

    /// Takes back "done": the block can be started again from the beginning.
    mutating func reopen(_ doneIndex: Int) {
        guard items.indices.contains(doneIndex), items[doneIndex].mark == .done else { return }
        items[doneIndex] = Item(items[doneIndex].block)
        if index == nil { index = doneIndex }
    }

    /// Call it every second.
    mutating func tick(at now: Date) -> Event? {
        if let awayUntil, now >= awayUntil {
            self.awayUntil = nil
            return .blockReady
        }
        guard status == .running, let time, time.left(at: now) <= 0 else { return nil }
        return finish(.done, at: now)
    }

    /// Applies an edited schedule. Marks and time of the blocks that are still there stay.
    mutating func update(_ blocks: [Block], at now: Date) {
        let oldItems = Dictionary(items.map { ($0.block.id, $0) }) { first, _ in first }
        let currentID = current?.id
        let hadNothingToDo = items.isEmpty
        items = blocks.map { block in
            guard var item = oldItems[block.id] else { return Item(block) }
            let change = block.minutes - item.block.minutes
            if change != 0 { item.time.add(minutes: change, at: now) }
            item.block = block
            return item
        }
        if let currentID {
            index = items.firstIndex { $0.block.id == currentID } ?? nextIndex(after: -1)
        } else if hadNothingToDo {
            index = nextIndex(after: -1)
        }
        if index == nil {
            shortBreak = nil
            awayUntil = nil
        }
    }

    // MARK: - Private

    private mutating func changeTime(_ change: (inout Countdown) -> Void) {
        if var time = shortBreak {
            change(&time)
            shortBreak = time
        } else if let index {
            change(&items[index].time)
        }
    }

    /// Rest starts by itself, everything else waits for the user.
    private mutating func arrive(at now: Date) -> Event {
        guard isRest else { return .blockReady }
        start(at: now)
        return .restStarted
    }

    /// The next open block. At the end of the day postponed must-do blocks come back.
    private func nextIndex(after index: Int) -> Int? {
        let openMust = items.indices.filter { items[$0].block.isMust && items[$0].mark != .done }
        return items.indices.first { $0 > index && items[$0].mark == .todo }
            ?? openMust.first { $0 > index }
            ?? openMust.first
    }
}
