import SwiftUI

/// The small panel that stays above other windows.
struct MiniPanel: View {
    let model: DayModel
    let isHovered: Bool
    let expand: () -> Void
    @State private var tip: String?

    var body: some View {
        let status = DayStatus(model)
        HStack(spacing: 9) {
            leading(status)
            VStack(alignment: .leading, spacing: 0) {
                Text(tip ?? status.title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.quiet)
                Text(status.detail)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(status.timeColor)
            }
            .lineLimit(1)
            .frame(width: 118, alignment: .leading)
            if isHovered { buttons }
        }
        .padding(.horizontal, 11)
        .frame(height: 44)
        .contentShape(Rectangle())
        // There is no room under the buttons, so the tip takes the place of the title.
        .onPreferenceChange(TipKey.self) { value in
            MainActor.assumeIsolated { tip = value?.text }
        }
    }

    @ViewBuilder
    private func leading(_ status: DayStatus) -> some View {
        if model.timer.status == .waiting {
            StartPauseButton(model: model, size: 26)
        } else {
            ProgressRing(progress: status.progress, colors: status.colors, symbol: status.symbol)
                .frame(width: 26, height: 26)
        }
    }

    @ViewBuilder
    private var buttons: some View {
        HStack(spacing: 6) {
            if model.timer.status != .finished {
                if model.timer.status != .waiting { StartPauseButton(model: model, size: 24) }
                DoneButton(model: model, size: 24)
                MoreTimeButton(model: model, size: 24)
            }
            RoundButton(
                symbol: "chevron.down", tip: String(localized: "Show the day"), size: 24, action: expand)
        }
    }
}

private struct ProgressRing: View {
    let progress: Double
    let colors: [Color]
    let symbol: String

    var body: some View {
        ZStack {
            Circle().stroke(colors[0].opacity(0.2), lineWidth: 3)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Palette.gradient(colors), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Image(systemName: symbol)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(colors[0])
        }
        .padding(1.5)
    }
}
