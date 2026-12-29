import AppKit
import SwiftUI

/// Draws the panels and the editor with sample data. The README pictures are made this way.
@MainActor
enum Snapshot {
    static func write(to folder: URL) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let model = sampleModel()
        let openBlockID = model.schedule.topicColumns.first?.id
        for isDark in [false, true] {
            let scheme: ColorScheme = isDark ? .dark : .light
            let name = isDark ? "dark" : "light"
            let mini = MiniPanel(model: model, isHovered: true) {}
            let day = DayPanel(model: model, openEditor: {}, setStaysOpen: { _ in }, collapse: {})
            try write(
                panel(mini, radius: 14, scheme: scheme), isDark: isDark,
                to: folder.appending(path: "mini-\(name).png"))
            try write(
                panel(day, radius: 18, scheme: scheme), isDark: isDark,
                to: folder.appending(path: "day-\(name).png"))
            for tab in [EditorView.Tab.day, .plan] {
                let editor = EditorView(model: model, tab: tab, openBlockID: openBlockID)
                    .frame(width: 760, height: 480)
                try write(editor, isDark: isDark, to: folder.appending(path: "editor-\(tab)-\(name).png"))
            }
        }
    }

    private static func sampleModel() -> DayModel {
        // A fixed moment, so the pictures change only together with the code.
        let start = CalendarDay(year: 2026, month: 3, day: 3).date
        let model = DayModel(schedule: .samplePlan, storage: nil, now: start)
        model.playSample(doneBlocks: 2, minutes: 37, from: start)
        return model
    }

    /// The real blur needs a window behind it, a picture has none.
    private static func panel(_ view: some View, radius: CGFloat, scheme: ColorScheme) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius)
        return
            view
            .fixedSize()
            .background(Palette.paper(scheme), in: shape)
            .overlay { shape.strokeBorder(Color.primary.opacity(0.14)) }
            .padding(1)
    }

    /// Uses a hidden window, because `ImageRenderer` cannot draw lists and text fields.
    private static func write(_ view: some View, isDark: Bool, to file: URL) throws {
        let host = NSHostingView(rootView: view)
        let size = host.fittingSize
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size), styleMask: .borderless, backing: .buffered,
            defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        window.backgroundColor = .clear
        window.contentView = host
        // Lists fill their rows and scroll a moment later.
        RunLoop.main.run(until: .now + 0.3)

        let scale = 2
        guard
            let bitmap = NSBitmapImageRep(
                bitmapDataPlanes: nil, pixelsWide: Int(size.width) * scale,
                pixelsHigh: Int(size.height) * scale,
                bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)
        else { throw CocoaError(.fileWriteUnknown) }
        bitmap.size = size
        host.cacheDisplay(in: host.bounds, to: bitmap)
        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try data.write(to: file)
    }
}
