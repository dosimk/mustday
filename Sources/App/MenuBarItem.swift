import AppKit

/// The current block in the menu bar. A left click shows the panel, a right click opens the menu.
@MainActor
final class MenuBarItem: NSObject {
    private let model: DayModel
    private let click: () -> Void
    private let openEditor: () -> Void
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

    init(model: DayModel, click: @escaping () -> Void, openEditor: @escaping () -> Void) {
        self.model = model
        self.click = click
        self.openEditor = openEditor
        super.init()
        statusItem.button?.target = self
        statusItem.button?.action = #selector(clickStatusItem)
        statusItem.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        statusItem.button?.imagePosition = .imageLeading
        statusItem.button?.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
    }

    func update() {
        guard let button = statusItem.button else { return }
        let status = DayStatus(model)
        let title = " " + status.menuBarTitle(model.timer.status)
        if button.title == title, button.image?.name() == status.symbol { return }
        let image = NSImage(systemSymbolName: status.symbol, accessibilityDescription: status.detail)
        image?.setName(status.symbol)
        button.image = image
        button.title = title
    }

    @objc private func clickStatusItem() {
        if NSApp.currentEvent?.type == .rightMouseUp {
            showMenu()
        } else {
            click()
        }
    }

    private func showMenu() {
        let menu = NSMenu()
        let edit = menu.addItem(
            withTitle: String(localized: "Set up the schedule…"), action: #selector(clickEdit),
            keyEquivalent: "")
        edit.target = self
        menu.addItem(.separator())
        menu.addItem(
            withTitle: String(localized: "Quit MustDay"), action: #selector(NSApplication.terminate),
            keyEquivalent: "")
        // With a permanent menu the left click would open it too.
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func clickEdit() { openEditor() }
}
