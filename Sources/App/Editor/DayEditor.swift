import SwiftUI

/// The first tab: day types and their blocks.
struct DayEditor: View {
    @Binding var schedule: Schedule
    @State private var selectedID: String?
    @State var openID: String?
    @State private var isRenaming = false
    @State private var isDeleting = false
    @State private var newName = ""

    private var index: Int {
        schedule.dayTypes.firstIndex { $0.id == selectedID } ?? 0
    }

    var body: some View {
        if schedule.dayTypes.isEmpty {
            Button("Add a day type", action: addDayType)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                dayTypes
                Text("Click a block to change it, drag it to move.").foregroundStyle(Palette.quiet)
                BlockEditor(
                    blocks: $schedule.dayTypes[index].blocks, openID: $openID, wakeUp: schedule.wakeUp)
                footer
            }
            .padding(16)
            .alert("Rename the day type", isPresented: $isRenaming) {
                TextField("Name", text: $newName)
                Button("Rename") { schedule.dayTypes[index].name = newName }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog("Delete “\(schedule.dayTypes[index].name)”?", isPresented: $isDeleting) {
                Button("Delete", role: .destructive) { schedule.dayTypes.remove(at: index) }
            }
        }
    }

    private var dayTypes: some View {
        HStack(spacing: 6) {
            ForEach(schedule.dayTypes) { dayType in
                let isSelected = dayType.id == schedule.dayTypes[index].id
                Button(dayType.name) { selectedID = dayType.id }
                    .buttonStyle(PillStyle(isSelected: isSelected))
            }
            MoreMenu {
                Button("New day type", action: addDayType)
                Button("Rename…") {
                    newName = schedule.dayTypes[index].name
                    isRenaming = true
                }
                Button("Delete…", role: .destructive) { isDeleting = true }
                    .disabled(schedule.dayTypes.count == 1)
            }
            Spacer()
            Text("Wake up").foregroundStyle(Palette.quiet)
            TimePicker(minutes: $schedule.wakeUp)
        }
    }

    private var footer: some View {
        HStack {
            Button(action: addBlock) {
                Label("Add a block", systemImage: "plus.circle.fill").foregroundStyle(Palette.accent[0])
            }
            .buttonStyle(.plain)
            Spacer()
            Text(summary).foregroundStyle(Palette.quiet)
        }
        .font(.system(size: 12, weight: .medium))
    }

    private var summary: String {
        let blocks = schedule.dayTypes[index].blocks
        let end = blockStartTimes(blocks, wakeUp: schedule.wakeUp).last ?? schedule.wakeUp
        let work = blocks.filter { $0.kind == .work }.reduce(0) { $0 + $1.minutes }
        return String(localized: "Until \(formatTimeOfDay(end)) · work \(formatMinutes(work))")
    }

    private func addBlock() {
        let block = Block(title: String(localized: "New block"))
        openID = block.id
        schedule.dayTypes[index].blocks.append(block)
    }

    private func addDayType() {
        let blocks = schedule.dayTypes.isEmpty ? [] : schedule.dayTypes[index].blocks
        let dayType = DayType(name: String(localized: "New day type"), blocks: blocks)
        schedule.dayTypes.append(dayType)
        selectedID = dayType.id
        newName = dayType.name
        isRenaming = true
    }
}
