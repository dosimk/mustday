import SwiftUI

/// The blocks of the day. A click goes to a block, a right click has more.
struct BlockList: View {
    let model: DayModel
    private static let rowHeight: CGFloat = 26
    private var visibleRows: Int { model.schedule.window.limited.visibleBlocks }

    var body: some View {
        if model.timer.items.count <= visibleRows {
            rows
        } else {
            ScrollViewReader { scroll in
                ScrollView { rows }
                    .scrollIndicators(.never)
                    // Half a row more shows that the list can be scrolled.
                    .frame(height: (CGFloat(visibleRows) + 0.5) * Self.rowHeight)
                    .task(id: visibleRows) { showCurrent(scroll) }
                    .onChange(of: model.timer.index) { showCurrent(scroll) }
            }
        }
    }

    private func showCurrent(_ scroll: ScrollViewProxy) {
        if let index = model.timer.index { scroll.scrollTo(index, anchor: .center) }
    }

    private var rows: some View {
        let times = model.startTimes
        return VStack(spacing: 0) {
            ForEach(Array(model.timer.items.enumerated()), id: \.offset) { index, item in
                BlockRow(item: item, isCurrent: index == model.timer.index, start: times[index])
                    .frame(height: Self.rowHeight)
                    .contentShape(Rectangle())
                    .onTapGesture { model.select(index) }
                    .contextMenu { actions(index, item) }
                    .id(index)
            }
        }
    }

    @ViewBuilder
    private func actions(_ index: Int, _ item: DayTimer.Item) -> some View {
        if item.mark == .done {
            Button("Not done yet") { model.reopen(index) }
        } else {
            Button("Go to this block") { model.select(index) }
            Button("Mark as done") { model.markDone(index) }
        }
    }
}

private struct BlockRow: View {
    let item: DayTimer.Item
    let isCurrent: Bool
    let start: Int

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(symbolColor)
                .frame(width: 18)
            Text(item.block.title)
                .fontWeight(isCurrent ? .bold : .medium)
                .foregroundStyle(isDim ? Palette.quiet : .primary)
                .lineLimit(1)
            if item.block.isMust {
                Image(systemName: "star.fill").font(.system(size: 9)).foregroundStyle(Palette.amber[0])
            }
            Spacer(minLength: 4)
            Text(formatTimeOfDay(start)).monospacedDigit().foregroundStyle(Palette.quiet)
        }
        .font(.system(size: 12))
        .padding(.horizontal, 8)
        .frame(maxHeight: .infinity)
        .background(
            isCurrent ? Palette.accent[0].opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 7))
    }

    private var isDim: Bool { !isCurrent && item.mark != .todo }

    private var symbol: String {
        if isCurrent { return "play.circle.fill" }
        switch item.mark {
        case .done: return "checkmark.circle.fill"
        case .skipped: return "arrow.uturn.down.circle"
        case .todo: return item.block.kind == .rest ? "cup.and.saucer.fill" : "circle"
        }
    }

    private var symbolColor: Color {
        if isCurrent { return Palette.accent[0] }
        if item.mark == .done { return Palette.done[0] }
        if item.mark == .skipped { return Palette.muted }
        return Palette.colors(of: item.block.kind)[0]
    }
}
