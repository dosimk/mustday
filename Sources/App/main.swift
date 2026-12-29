import AppKit

let arguments = CommandLine.arguments
let app = NSApplication.shared

// MustDay --snapshot <folder>
if arguments.count >= 3, arguments[1] == "--snapshot" {
    try Snapshot.write(to: URL(filePath: arguments[2]))
    exit(0)
}

// MustDay --data <folder>: try the app without touching the real schedule.
let isTrial = arguments.count >= 3 && arguments[1] == "--data"
let storage = isTrial ? Storage(folder: URL(filePath: arguments[2])) : .standard

// Two copies would overwrite each other's files.
let identifier = Bundle.main.bundleIdentifier ?? ""
if !isTrial, NSRunningApplication.runningApplications(withBundleIdentifier: identifier).count > 1 {
    exit(0)
}

app.setActivationPolicy(.accessory)
let delegate = AppDelegate(model: DayModel(schedule: loadSchedule(from: storage), storage: storage))
app.delegate = delegate
app.run()

@MainActor
func loadSchedule(from storage: Storage) -> Schedule {
    do {
        if let schedule = try storage.loadSchedule() { return schedule }
        let sample = Schedule.sample
        try storage.save(sample)
        return sample
    } catch {
        askAboutDamagedSchedule(storage, error)
        return .sample
    }
}

/// Quits unless the user agrees to start again with the sample.
@MainActor
func askAboutDamagedSchedule(_ storage: Storage, _ error: Error) {
    let alert = NSAlert()
    alert.messageText = String(localized: "The schedule file cannot be read")
    alert.informativeText = "\(storage.scheduleFile.path)\n\n\(describe(error))"
    alert.addButton(withTitle: String(localized: "Show the file and quit"))
    alert.addButton(withTitle: String(localized: "Keep a copy and start again"))
    app.activate()
    if alert.runModal() == .alertFirstButtonReturn {
        NSWorkspace.shared.activateFileViewerSelecting([storage.scheduleFile])
        exit(0)
    }
    do {
        try storage.setScheduleAside()
    } catch {
        // Starting now would overwrite the damaged file.
        NSAlert(error: error).runModal()
        exit(1)
    }
}
