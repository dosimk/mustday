import AppKit
import SwiftUI

/// Connects the parts: the model tells the others about changes and signals.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model: DayModel
    private let alerts: Alerts
    private let panel: PanelController
    private let menuBar: MenuBarItem

    init(model: DayModel) {
        self.model = model
        alerts = Alerts(model: model)
        let editor = EditorWindow(model: model)
        let panel = PanelController(model: model, openEditor: editor.show)
        self.panel = panel
        menuBar = MenuBarItem(model: model, click: panel.toggle, openEditor: editor.show)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = makeMainMenu()
        model.onChange = { [weak self] in self?.menuBar.update() }
        model.onSignal = { [weak self] signal in
            self?.alerts.announce(signal)
            self?.panel.show()
        }
        alerts.activate()
        menuBar.update()
        panel.show()
        startTimer()
        pauseWhileAsleep()
    }

    func applicationWillTerminate(_ notification: Notification) {
        model.save()
    }

    private func startTimer() {
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.model.tick() }
        }
        // Lets macOS join this wake-up with others and save power.
        timer.tolerance = 0.2
        RunLoop.main.add(timer, forMode: .common)
    }

    /// A closed laptop should not use up the time of a block.
    private func pauseWhileAsleep() {
        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) {
            [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.model.timer.status == .running else { return }
                self.model.pause()
            }
        }
    }

    /// It is not visible, but without it Cmd+C, Cmd+V and Cmd+W do nothing in the editor.
    private func makeMainMenu() -> NSMenu {
        let edit = NSMenu()
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll), keyEquivalent: "a")
        edit.addItem(withTitle: "Close", action: #selector(NSWindow.performClose), keyEquivalent: "w")
        let main = NSMenu()
        // The first item is always the menu of the app.
        main.addItem(NSMenuItem())
        let item = NSMenuItem()
        item.submenu = edit
        main.addItem(item)
        return main
    }
}
