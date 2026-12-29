import SwiftUI

/// Texts and colors for the current moment. The small panel, the big one and the menu bar share them.
@MainActor
struct DayStatus {
    let title: String
    let note: String
    let detail: String
    let symbol: String
    let colors: [Color]
    let progress: Double
    let timeColor: Color

    init(_ model: DayModel) {
        let timer = model.timer
        let block = timer.current
        let left = timer.time?.left(at: model.now) ?? 0
        progress = timer.time?.progress(at: model.now) ?? 1
        let isUrgent = timer.finalSeconds(at: model.now) != nil

        if timer.items.isEmpty {
            title = String(localized: "No blocks today")
        } else if timer.shortBreak != nil {
            title = String(localized: "Break")
        } else {
            title = block?.title ?? String(localized: "Day is over")
        }

        if timer.shortBreak != nil {
            note = String(localized: "Next: \(block?.title ?? "")")
        } else {
            note = block?.note ?? ""
        }

        let minutes = String(localized: "\(minutesUp(left)) min")
        switch timer.status {
        case .waiting:
            detail = String(localized: "Time to start")
            symbol = "play.fill"
        case .running:
            detail = isUrgent ? formatClock(left) : minutes
            symbol = timer.isRest ? "cup.and.saucer.fill" : "timer"
        case .paused:
            detail = minutes
            symbol = "pause.fill"
        case .away:
            let awayLeft = minutesUp(timer.awayUntil?.timeIntervalSince(model.now) ?? 0)
            detail = String(localized: "Back in \(awayLeft) min")
            symbol = "cup.and.saucer.fill"
        case .finished:
            detail = String(localized: "\(timer.mustDone) of \(timer.mustTotal)")
            symbol = "checkmark"
        }

        if isUrgent {
            colors = Palette.urgent
        } else if timer.status == .finished {
            colors = Palette.done
        } else if timer.isRest || timer.status == .away {
            colors = Palette.away
        } else {
            colors = block.map { Palette.colors(of: $0.kind) } ?? Palette.accent
        }

        if isUrgent {
            timeColor = Palette.urgent[0]
        } else if timer.status == .running {
            timeColor = Palette.done[0]
        } else {
            timeColor = Palette.quiet
        }
    }

    /// Long titles would push other icons out of the menu bar.
    func menuBarTitle(_ status: DayTimer.Status) -> String {
        let limit = 16
        let short =
            title.count > limit ? title.prefix(limit - 1).trimmingCharacters(in: .whitespaces) + "…" : title
        switch status {
        case .running, .paused: return "\(short) \(detail)"
        case .away: return detail
        case .waiting, .finished: return short
        }
    }
}
