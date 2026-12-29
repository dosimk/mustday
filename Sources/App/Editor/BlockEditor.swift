import SwiftUI

/// The blocks of one day type. One of them can be open to change its settings.
struct BlockEditor: View {
    @Binding var blocks: [Block]
    @Binding var openID: String?
    let wakeUp: Int

    var body: some View {
        let times = blockStartTimes(blocks, wakeUp: wakeUp)
        ScrollViewReader { scroll in
            List {
                ForEach($blocks) { $block in
                    let position = blocks.firstIndex { $0.id == block.id } ?? 0
                    BlockRow(block: $block, openID: $openID, start: times[position]) {
                        blocks.removeAll { $0.id == block.id }
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 2.5, leading: 0, bottom: 2.5, trailing: 0))
                }
                .onMove { blocks.move(fromOffsets: $0, toOffset: $1) }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .onChange(of: blocks.count) { scroll.scrollTo(openID) }
        }
    }
}

private struct BlockRow: View {
    @Binding var block: Block
    @Binding var openID: String?
    let start: Int
    let delete: () -> Void

    var body: some View {
        ExpandableRow(id: block.id, openID: $openID) {
            Text(formatTimeOfDay(start)).monospacedDigit().foregroundStyle(Palette.quiet).frame(width: 38)
            icon
            Text(block.title).font(.system(size: 13, weight: .medium)).lineLimit(1)
            if block.isMust {
                Image(systemName: "star.fill").font(.system(size: 9)).foregroundStyle(Palette.amber[0])
            }
            Spacer()
            Text(formatMinutes(block.minutes)).foregroundStyle(Palette.quiet)
        } details: {
            settings
        }
        .font(.system(size: 12))
    }

    private var icon: some View {
        Image(systemName: block.kind.symbol)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 22, height: 22)
            .background(
                Palette.gradient(Palette.colors(of: block.kind)), in: RoundedRectangle(cornerRadius: 6))
    }

    @ViewBuilder
    private var settings: some View {
        SettingRow(name: Text("Name")) {
            TextField("", text: $block.title).textFieldStyle(.roundedBorder)
        }
        SettingRow(name: Text("How long")) { MinutesField(minutes: $block.minutes, range: 5...600) }
        SettingRow(name: Text("Break after it")) { MinutesField(minutes: $block.breakAfter, range: 0...60) }
        SettingRow(name: Text("Kind")) {
            Picker("", selection: $block.kind) {
                ForEach(Block.Kind.allCases, id: \.self) { Text($0.name) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
        }
        SettingRow(name: Text("Must be done")) {
            toggle($block.isMust)
            hint("Reminds you until you start")
        }
        SettingRow(name: Text("New topic every day")) {
            toggle($block.hasTopic)
            hint("Topics are set on the “Plan” tab")
        }
        SettingRow(name: Text("Note")) {
            TextField("", text: $block.note).textFieldStyle(.roundedBorder)
        }
        Button("Delete the block", role: .destructive, action: delete)
            .buttonStyle(.plain)
            .foregroundStyle(Palette.urgent[0])
    }

    private func toggle(_ isOn: Binding<Bool>) -> some View {
        Toggle("", isOn: isOn).toggleStyle(.switch).controlSize(.mini).labelsHidden()
    }

    private func hint(_ text: LocalizedStringKey) -> some View {
        Text(text).font(.system(size: 11)).foregroundStyle(Palette.faint)
    }
}
