import SwiftUI

/// macOS shows tooltips after a second and only in the active window. These appear at once.
struct Tip: Equatable {
    let text: String
    let bounds: Anchor<CGRect>

    static func == (left: Tip, right: Tip) -> Bool { left.text == right.text }
}

struct TipKey: PreferenceKey {
    static let defaultValue: Tip? = nil

    static func reduce(value: inout Tip?, nextValue: () -> Tip?) {
        value = value ?? nextValue()
    }
}

private struct TipModifier: ViewModifier {
    let text: String
    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .onPointerOver { isHovered = $0 }
            .anchorPreference(key: TipKey.self, value: .bounds) { bounds in
                isHovered ? Tip(text: text, bounds: bounds) : nil
            }
            .accessibilityLabel(text)
    }
}

/// Draws the tip under its button and keeps it inside the panel.
struct TipLayer: View {
    let tip: Tip?
    @State private var width: CGFloat = 0

    var body: some View {
        GeometryReader { panel in
            if let tip {
                let button = panel[tip.bounds]
                Text(tip.text)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(white: 0.32), in: RoundedRectangle(cornerRadius: 6))
                    .fixedSize()
                    .onGeometryChange(for: CGFloat.self) {
                        $0.size.width
                    } action: {
                        width = $0
                    }
                    .offset(
                        x: min(max(8, button.midX - width / 2), panel.size.width - width - 8),
                        y: button.maxY + 5)
            }
        }
        .allowsHitTesting(false)
    }
}

/// `onHover` can miss a window that is not active, and the panel never is.
private struct PointerArea: NSViewRepresentable {
    let action: (Bool) -> Void

    func makeNSView(context: Context) -> AreaView { AreaView() }
    func updateNSView(_ view: AreaView, context: Context) { view.action = action }

    final class AreaView: NSView {
        var action: (Bool) -> Void = { _ in }

        override func updateTrackingAreas() {
            super.updateTrackingAreas()
            trackingAreas.forEach(removeTrackingArea)
            let options: NSTrackingArea.Options = [.mouseEnteredAndExited, .activeAlways, .inVisibleRect]
            addTrackingArea(NSTrackingArea(rect: .zero, options: options, owner: self))
        }

        override func mouseEntered(with event: NSEvent) { action(true) }
        override func mouseExited(with event: NSEvent) { action(false) }
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}

extension View {
    func tip(_ text: String) -> some View { modifier(TipModifier(text: text)) }

    func onPointerOver(_ action: @escaping (Bool) -> Void) -> some View {
        background { PointerArea(action: action) }
    }
}
