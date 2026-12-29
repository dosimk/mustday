import Foundation

/// 52:18 or 1:05:00.
func formatClock(_ seconds: Double) -> String {
    let total = Int(seconds.rounded(.up))
    let minutes = total / 60 % 60
    if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, minutes, total % 60) }
    return String(format: "%d:%02d", minutes, total % 60)
}

/// 540 -> 09:00. Works after midnight too.
func formatTimeOfDay(_ minutes: Int) -> String {
    String(format: "%02d:%02d", minutes / 60 % 24, minutes % 60)
}

/// 90 -> "1 hr, 30 min" in the language of the locale.
func formatMinutes(_ minutes: Int, locale: Locale = .current) -> String {
    let style = Duration.UnitsFormatStyle.units(allowed: [.hours, .minutes], width: .abbreviated)
    return Duration.seconds(minutes * 60).formatted(style.locale(locale))
}

/// Rounds seconds up to minutes, so "1 min" stays until the very end.
func minutesUp(_ seconds: Double) -> Int {
    max(0, Int((seconds / 60).rounded(.up)))
}
