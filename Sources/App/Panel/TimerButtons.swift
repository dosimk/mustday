import SwiftUI

struct RoundButton: View {
    let symbol: String
    let tip: String
    var color = Color.primary
    /// Filled buttons are for the main action.
    var fill: [Color]?
    var size: CGFloat = 30
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size * 0.43, weight: .semibold))
                .foregroundStyle(fill == nil ? color : .white)
                .frame(width: size, height: size)
                .background(background, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(PressStyle())
        .tip(tip)
    }

    private var background: AnyShapeStyle {
        if let fill { return AnyShapeStyle(Palette.gradient(fill)) }
        return AnyShapeStyle(color.opacity(0.18))
    }
}

private struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct StartPauseButton: View {
    let model: DayModel
    var size: CGFloat = 36

    var body: some View {
        if model.timer.status == .running {
            RoundButton(
                symbol: "pause.fill", tip: String(localized: "Pause"), fill: Palette.accent, size: size,
                action: model.pause)
        } else {
            RoundButton(
                symbol: "play.fill", tip: String(localized: "Start"), fill: Palette.accent, size: size,
                action: model.start)
        }
    }
}

struct DoneButton: View {
    let model: DayModel
    var size: CGFloat = 30

    var body: some View {
        RoundButton(
            symbol: "checkmark", tip: doneTip, color: Palette.done[0], size: size
        ) { model.finish(.done) }
    }

    private var doneTip: String {
        model.timer.shortBreak == nil ? String(localized: "Done") : String(localized: "End the break")
    }
}

struct MoreTimeButton: View {
    let model: DayModel
    var size: CGFloat = 30

    var body: some View {
        RoundButton(
            symbol: "goforward.10", tip: String(localized: "10 more minutes"), color: Palette.amber[0],
            size: size, action: model.addTenMinutes)
    }
}

/// The row under the time in the big panel.
struct TimerButtons: View {
    let model: DayModel

    var body: some View {
        HStack(spacing: 8) {
            StartPauseButton(model: model)
            DoneButton(model: model)
            MoreTimeButton(model: model)
            if !model.timer.isRest {
                RoundButton(
                    symbol: "cup.and.saucer.fill", tip: awayTip, color: Palette.away[0],
                    action: model.stepAway)
                RoundButton(symbol: "forward.end.fill", tip: skipTip, color: Palette.muted) {
                    model.finish(.skipped)
                }
            }
        }
    }

    private var awayTip: String {
        String(localized: "Step away for \(model.schedule.reminders.awayMinutes) min")
    }

    private var skipTip: String {
        let isMust = model.timer.current?.isMust == true
        return isMust ? String(localized: "Postpone to the end of the day") : String(localized: "Skip")
    }
}
