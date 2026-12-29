import AppKit
import UserNotifications

/// Sounds and notifications. The notification about a block can start it without opening the panel.
@MainActor
final class Alerts: NSObject, UNUserNotificationCenterDelegate {
    private let model: DayModel
    private let tick = NSSound(named: "Tink")
    private nonisolated static let readyCategory = "ready"
    private nonisolated static let startAction = "start"
    private nonisolated static let moreTimeAction = "moreTime"

    init(model: DayModel) {
        self.model = model
        super.init()
        tick?.volume = 0.4
    }

    func activate() {
        let center = UNUserNotificationCenter.current()
        let start = UNNotificationAction(identifier: Self.startAction, title: String(localized: "Start"))
        let moreTime = UNNotificationAction(
            identifier: Self.moreTimeAction, title: String(localized: "10 more minutes"))
        center.setNotificationCategories([
            UNNotificationCategory(
                identifier: Self.readyCategory, actions: [start, moreTime], intentIdentifiers: [])
        ])
        center.delegate = self
        Task { _ = try? await center.requestAuthorization(options: [.alert]) }
    }

    func announce(_ signal: DayModel.Signal) {
        switch signal {
        case .timer(.restStarted):
            let minutes = Int((model.timer.time?.length ?? 0) / 60)
            send(
                String(localized: "Time for a break"), String(localized: "\(formatMinutes(minutes))"),
                sound: "Glass")
        case .timer(.blockReady):
            let block = model.timer.current
            send(
                String(localized: "Time to start: \(block?.title ?? "")"), readyText(block), sound: "Hero",
                category: Self.readyCategory)
        case .timer(.dayFinished):
            send(
                String(localized: "Day is over"),
                String(localized: "Must-do blocks: \(model.timer.mustDone) of \(model.timer.mustTotal)"),
                sound: "Glass")
        case .finalSeconds:
            tick?.stop()
            tick?.play()
        case .bedtime:
            send(String(localized: "Time to sleep"), "", sound: "Glass")
        case .newDay:
            break
        }
    }

    private func readyText(_ block: Block?) -> String {
        guard let block, block.note.isEmpty else { return block?.note ?? "" }
        return block.isMust ? String(localized: "Do not feel like it? Start with 5 minutes") : ""
    }

    private func send(_ title: String, _ body: String, sound: String, category: String = "") {
        NSSound(named: sound)?.play()
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.categoryIdentifier = category
        // One identifier: a new message replaces the old one.
        let request = UNNotificationRequest(identifier: "now", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse
    ) async {
        let action = response.actionIdentifier
        await MainActor.run {
            if action == Self.startAction { model.start() }
            if action == Self.moreTimeAction { model.addTenMinutes() }
        }
    }
}
