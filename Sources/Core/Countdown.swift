import Foundation

/// Time that can be paused and extended. All values are in seconds.
struct Countdown: Codable, Equatable, Sendable {
    private(set) var length: Double
    private var remaining: Double
    private var endsAt: Date?

    init(minutes: Int) {
        length = Double(minutes * 60)
        remaining = length
    }

    var isRunning: Bool { endsAt != nil }
    var isStarted: Bool { isRunning || remaining < length }

    func left(at now: Date) -> Double {
        guard let endsAt else { return remaining }
        return max(0, endsAt.timeIntervalSince(now))
    }

    /// From 0 to 1.
    func progress(at now: Date) -> Double {
        length > 0 ? min(1, max(0, 1 - left(at: now) / length)) : 1
    }

    mutating func start(at now: Date) {
        if !isRunning { endsAt = now.addingTimeInterval(remaining) }
    }

    mutating func pause(at now: Date) {
        remaining = left(at: now)
        endsAt = nil
    }

    /// A negative number makes it shorter, but one minute always stays.
    mutating func add(minutes: Int, at now: Date) {
        let seconds = max(Double(minutes * 60), 60 - left(at: now))
        length = max(60, length + seconds)
        remaining += seconds
        endsAt = endsAt?.addingTimeInterval(seconds)
    }
}
