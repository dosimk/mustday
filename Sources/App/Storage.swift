import Foundation

/// The only file that reads and writes the user's data.
struct Storage {
    let folder: URL

    static var standard: Storage {
        Storage(folder: URL.applicationSupportDirectory.appending(path: "MustDay"))
    }

    var scheduleFile: URL { folder.appending(path: "schedule.json") }
    private var timerFile: URL { folder.appending(path: "today.json") }
    private var completeDaysFile: URL { folder.appending(path: "complete-days.json") }

    /// When the schedule was changed, in the app or outside of it.
    var scheduleDate: Date? {
        let attributes = try? FileManager.default.attributesOfItem(atPath: scheduleFile.path)
        return attributes?[.modificationDate] as? Date
    }

    /// nil if there is no schedule yet. A damaged file throws, so it is never overwritten by accident.
    func loadSchedule() throws -> Schedule? {
        guard FileManager.default.fileExists(atPath: scheduleFile.path) else { return nil }
        return try JSONDecoder().decode(Schedule.self, from: Data(contentsOf: scheduleFile))
    }

    func loadTimer() -> DayTimer? {
        guard let data = try? Data(contentsOf: timerFile) else { return nil }
        return try? JSONDecoder().decode(DayTimer.self, from: data)
    }

    func loadCompleteDays() -> Set<CalendarDay> {
        guard let data = try? Data(contentsOf: completeDaysFile) else { return [] }
        return (try? JSONDecoder().decode(Set<CalendarDay>.self, from: data)) ?? []
    }

    func save(_ schedule: Schedule) throws {
        try write(schedule, to: scheduleFile)
    }

    func save(_ timer: DayTimer) throws {
        try write(timer, to: timerFile)
    }

    func save(_ completeDays: Set<CalendarDay>) throws {
        try write(completeDays.sorted(), to: completeDaysFile)
    }

    /// Moves a damaged schedule aside and returns its new place.
    func setScheduleAside() throws {
        let name = "schedule-damaged-\(Int(Date.now.timeIntervalSince1970)).json"
        try FileManager.default.moveItem(at: scheduleFile, to: folder.appending(path: name))
    }

    private func write(_ value: some Encodable, to file: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try encoder.encode(value).write(to: file, options: .atomic)
    }
}

/// Swift hides the name of the wrong field deep inside the error.
func describe(_ error: Error) -> String {
    guard let error = error as? DecodingError else { return error.localizedDescription }
    switch error {
    case .keyNotFound(let key, let context):
        return path(context.codingPath + [key]) + context.debugDescription
    case .typeMismatch(_, let context), .valueNotFound(_, let context), .dataCorrupted(let context):
        return path(context.codingPath) + context.debugDescription
    @unknown default:
        return error.localizedDescription
    }
}

private func path(_ keys: [CodingKey]) -> String {
    if keys.isEmpty { return "" }
    return keys.map(\.stringValue).joined(separator: " > ") + ": "
}
