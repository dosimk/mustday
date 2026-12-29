import SwiftUI

/// What the floating window shows: the small or the big panel on a half transparent background.
struct PanelContent: View {
    let model: DayModel
    let openEditor: () -> Void
    let setExpanded: (Bool) -> Void
    let setStaysOpen: (Bool) -> Void
    let onResize: (CGSize) -> Void
    @State private var isHovered = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        content
            .fixedSize()
            .background {
                Glass(radius: radius).opacity(layerOpacity)
                // The blur alone looks gray.
                RoundedRectangle(cornerRadius: radius).fill(Palette.paper(colorScheme).opacity(layerOpacity))
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius).strokeBorder(border, lineWidth: isReady ? 2 : 1)
            }
            .onPointerOver { isHovered = $0 }
            .onGeometryChange(for: CGSize.self) {
                $0.size
            } action: {
                onResize($0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .ignoresSafeArea()
    }

    @ViewBuilder
    private var content: some View {
        if model.isExpanded {
            DayPanel(
                model: model, openEditor: openEditor, setStaysOpen: setStaysOpen,
                collapse: { setExpanded(false) })
        } else {
            MiniPanel(model: model, isHovered: isHovered) { setExpanded(true) }
        }
    }

    /// Two layers together let through exactly the chosen part of what is behind.
    private var layerOpacity: Double {
        1 - (Double(model.schedule.window.limited.transparencyPercent) / 100).squareRoot()
    }
    private var radius: CGFloat { model.isExpanded ? 18 : 14 }
    private var isUrgent: Bool { model.timer.finalSeconds(at: model.now) != nil }
    private var isReady: Bool { !model.isExpanded && (isUrgent || model.timer.status == .waiting) }

    private var border: AnyShapeStyle {
        if !isReady { return AnyShapeStyle(Color.primary.opacity(0.14)) }
        return AnyShapeStyle(Palette.gradient(isUrgent ? Palette.urgent : Palette.accent))
    }
}

/// The blurred desktop behind the panel. "Reduce transparency" in System Settings makes it solid.
private struct Glass: NSViewRepresentable {
    let radius: CGFloat

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .popover
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {
        view.maskImage = Self.mask(radius: radius)
    }

    private static func mask(radius: CGFloat) -> NSImage {
        let side = radius * 2 + 1
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { area in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: area, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}
