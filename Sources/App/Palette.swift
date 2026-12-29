import SwiftUI

/// White and light blue with a little warm gold. The first of a pair is for icons and text, both together make a gradient.
enum Palette {
    static let accent = [color(0x1E88D6), color(0x5CBBF2)]
    static let done = [color(0x1BA088), color(0x5CCBB4)]
    static let amber = [color(0xE99A0C), color(0xF9C452)]
    static let away = [color(0x5876DC), color(0x94ABF0)]
    static let urgent = [color(0xDC4540), color(0xF27C6F)]
    static let muted = color(0x6B8094)

    /// Second text: darker than the system one, which is hard to read on white.
    static let quiet = Color.primary.opacity(0.72)
    /// Hints and small signs.
    static let faint = Color.primary.opacity(0.5)

    /// Rows and cards. Half transparent, so it fits a light and a dark window.
    static let surface = color(0x1E88D6).opacity(0.09)

    static func paper(_ scheme: ColorScheme) -> Color {
        scheme == .light ? .white : color(0x15191E)
    }

    static func colors(of kind: Block.Kind) -> [Color] {
        switch kind {
        case .work: accent
        case .life: done
        case .rest: amber
        }
    }

    static func gradient(_ colors: [Color]) -> LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// For example `0xFF8000` is orange.
    private static func color(_ hex: Int) -> Color {
        let parts = [hex >> 16, hex >> 8, hex].map { Double($0 & 0xFF) / 255 }
        return Color(red: parts[0], green: parts[1], blue: parts[2])
    }
}

extension Block.Kind {
    var symbol: String {
        switch self {
        case .work: "briefcase.fill"
        case .life: "figure.walk"
        case .rest: "cup.and.saucer.fill"
        }
    }

    var name: LocalizedStringKey {
        switch self {
        case .work: "Work"
        case .life: "Home and sport"
        case .rest: "Rest"
        }
    }
}
