import AppKit
import SwiftUI

/// The floating window: shows the small or the big panel, keeps its place and stays on the screen.
@MainActor
final class PanelController: NSObject, NSWindowDelegate {
    private let model: DayModel
    private let panel: NSPanel
    private var clickMonitor: Any?
    private var isPlacing = false
    private static let cornerKey = "panelCorner"
    private static let staysOpenKey = "panelStaysOpen"

    init(model: DayModel, openEditor: @escaping () -> Void) {
        self.model = model
        panel = NSPanel(
            contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true
        )
        super.init()

        let content = PanelContent(
            model: model, openEditor: openEditor,
            setExpanded: { [weak self] in self?.setExpanded($0) },
            setStaysOpen: { [weak self] in self?.setStaysOpen($0) },
            onResize: { [weak self] in self?.resize(to: $0) })
        let host = PanelHostingView(rootView: content)
        host.sizingOptions = []
        panel.contentView = host
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.delegate = self
        model.staysOpen = UserDefaults.standard.bool(forKey: Self.staysOpenKey)
        setExpanded(model.staysOpen)
    }

    func show() { panel.orderFrontRegardless() }

    func toggle() {
        if panel.isVisible { hide() } else { show() }
    }

    private func hide() {
        if !model.staysOpen { setExpanded(false) }
        panel.orderOut(nil)
    }

    private func setExpanded(_ isExpanded: Bool) {
        guard model.isExpanded != isExpanded else { return }
        model.isExpanded = isExpanded
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        clickMonitor = nil
        guard isExpanded else { return }
        // Clicks in other apps make the panel small again, so it does not cover them.
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, !self.model.staysOpen else { return }
                self.setExpanded(false)
            }
        }
    }

    private func setStaysOpen(_ staysOpen: Bool) {
        model.staysOpen = staysOpen
        UserDefaults.standard.set(staysOpen, forKey: Self.staysOpenKey)
    }

    /// The top right corner stays in place, unless the panel would leave the screen.
    private func resize(to size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        let corner = savedCorner ?? defaultCorner
        let screen = NSScreen.screens.first { $0.frame.contains(corner) } ?? NSScreen.main
        let area = screen?.visibleFrame ?? .zero
        var origin = NSPoint(x: corner.x - size.width, y: corner.y - size.height)
        origin.x = max(area.minX, min(origin.x, area.maxX - size.width))
        origin.y = max(area.minY, min(origin.y, area.maxY - size.height))
        isPlacing = true
        panel.setFrame(NSRect(origin: origin, size: size), display: true)
        panel.invalidateShadow()
        isPlacing = false
    }

    private var defaultCorner: NSPoint {
        let area = NSScreen.main?.visibleFrame ?? .zero
        return NSPoint(x: area.maxX - 16, y: area.maxY - 12)
    }

    private var savedCorner: NSPoint? {
        guard let text = UserDefaults.standard.string(forKey: Self.cornerKey) else { return nil }
        let corner = NSPointFromString(text)
        // The screen can be gone since the last time.
        let isOnScreen = NSScreen.screens.contains { $0.frame.insetBy(dx: -1, dy: -1).contains(corner) }
        return isOnScreen ? corner : nil
    }

    func windowDidMove(_ notification: Notification) {
        if isPlacing { return }
        let corner = NSPoint(x: panel.frame.maxX, y: panel.frame.maxY)
        UserDefaults.standard.set(NSStringFromPoint(corner), forKey: Self.cornerKey)
    }
}

/// Buttons work with the first click even when another app is active.
private final class PanelHostingView: NSHostingView<PanelContent> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}
