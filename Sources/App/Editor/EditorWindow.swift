import AppKit
import SwiftUI

/// The window where the whole schedule is set up. Changes work at once, there is no "Save" button.
@MainActor
final class EditorWindow: NSObject, NSWindowDelegate {
    private let model: DayModel
    private var window: NSWindow?

    init(model: DayModel) {
        self.model = model
    }

    func show() {
        if window == nil { window = makeWindow() }
        NSApp.activate()
        window?.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 760, height: 620),
            styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: true)
        window.title = String(localized: "Schedule")
        window.contentViewController = NSHostingController(rootView: EditorView(model: model))
        window.setContentSize(NSSize(width: 760, height: 620))
        window.contentMinSize = NSSize(width: 600, height: 400)
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }

    /// SwiftUI redraws even a closed window, so it lives only while it is open.
    func windowWillClose(_ notification: Notification) {
        window = nil
    }
}

struct EditorView: View {
    enum Tab: CaseIterable {
        case day, plan, settings

        var name: LocalizedStringKey {
            switch self {
            case .day: "My day"
            case .plan: "Plan"
            case .settings: "Settings"
            }
        }
    }

    @Bindable var model: DayModel
    @Environment(\.colorScheme) private var colorScheme
    @State var tab = Tab.day
    var openBlockID: String?

    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $tab) {
                ForEach(Tab.allCases, id: \.self) { Text($0.name) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
            .padding(12)
            Divider()
            content.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Palette.paper(colorScheme))
        .tint(Palette.accent[0])
    }

    @ViewBuilder
    private var content: some View {
        switch tab {
        case .day: DayEditor(schedule: $model.schedule, openID: openBlockID)
        case .plan: PlanEditor(schedule: $model.schedule, today: model.plan.day)
        case .settings: SettingsEditor(reminders: $model.schedule.reminders, window: $model.schedule.window)
        }
    }
}
