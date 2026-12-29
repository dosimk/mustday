import SwiftUI

/// The big panel: the current block and the list of the day.
struct DayPanel: View {
    let model: DayModel
    let openEditor: () -> Void
    let setStaysOpen: (Bool) -> Void
    let collapse: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            header
            if let error = model.scheduleError ?? model.saveError {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.urgent[0])
            }
            CurrentBlock(model: model)
            if !model.timer.items.isEmpty { BlockList(model: model) }
        }
        .padding(13)
        .frame(width: 310)
        .overlayPreferenceValue(TipKey.self) { TipLayer(tip: $0) }
    }

    private var header: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(dayTitle).font(.system(size: 13, weight: .semibold))
                if model.plan.number != nil {
                    Text(dateText).font(.system(size: 11)).foregroundStyle(Palette.quiet)
                }
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            if model.timer.mustTotal > 0 {
                counter("star.fill", String(localized: "\(model.timer.mustDone) of \(model.timer.mustTotal)"))
                    .tip(String(localized: "Must-do blocks done today"))
                counter("flame.fill", "\(model.streakDays)")
                    .tip(String(localized: "Days in a row with all must-do blocks"))
            }
            menu
            pin
            Button(action: collapse) { Image(systemName: "chevron.up").frame(width: 18, height: 18) }
                .buttonStyle(.plain)
                .foregroundStyle(Palette.quiet)
                .tip(String(localized: "Make it small"))
        }
    }

    private var dateText: String {
        model.plan.day.date.formatted(.dateTime.weekday(.abbreviated).day().month(.wide))
    }

    private var dayTitle: String {
        guard let number = model.plan.number, let total = model.plan.total else { return dateText }
        return String(localized: "Day \(number) of \(total)")
    }

    private func counter(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 3) {
            Image(systemName: symbol).foregroundStyle(Palette.amber[0])
            Text(text).foregroundStyle(Palette.quiet)
        }
        .font(.system(size: 11))
        .fixedSize()
    }

    private var menu: some View {
        Button(action: openEditor) { Image(systemName: "slider.horizontal.3").frame(width: 18, height: 18) }
            .buttonStyle(.plain)
            .foregroundStyle(Palette.quiet)
            .tip(String(localized: "Set up the schedule"))
    }

    private var pin: some View {
        Button {
            setStaysOpen(!model.staysOpen)
        } label: {
            Image(systemName: model.staysOpen ? "pin.fill" : "pin").frame(width: 18, height: 18)
        }
        .buttonStyle(.plain)
        .foregroundStyle(model.staysOpen ? Palette.accent[0] : Palette.quiet)
        .tip(model.staysOpen ? String(localized: "Unpin") : String(localized: "Keep it open"))
    }
}

private struct CurrentBlock: View {
    let model: DayModel

    var body: some View {
        let status = DayStatus(model)
        VStack(alignment: .leading, spacing: 8) {
            Text(status.title).font(.system(size: 14, weight: .semibold))
            if !status.note.isEmpty {
                Text(status.note)
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.quiet)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let time = model.timer.time {
                timeRow(status, left: time.left(at: model.now))
                bar(status)
                TimerButtons(model: model)
            } else if !model.timer.items.isEmpty {
                Text("Must-do blocks: \(status.detail)").font(.system(size: 12)).foregroundStyle(
                    Palette.quiet)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 13))
    }

    private func timeRow(_ status: DayStatus, left: Double) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(formatClock(left))
                .font(.system(size: 34, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(status.timeColor)
            Spacer()
            if model.timer.status == .away {
                Text(status.detail).font(.system(size: 11)).foregroundStyle(Palette.away[0])
            }
        }
    }

    private func bar(_ status: DayStatus) -> some View {
        GeometryReader { area in
            Capsule().fill(status.colors[0].opacity(0.18))
            Capsule()
                .fill(Palette.gradient(status.colors))
                .frame(width: area.size.width * status.progress)
        }
        .frame(height: 5)
    }
}
