import SwiftUI

/// One row for every day of the plan. The open one shows its topics.
struct PlanDays: View {
    @Binding var schedule: Schedule
    let today: CalendarDay
    @State private var openNumber: Int?

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                LazyVStack(spacing: 5) {
                    ForEach(1...max(1, schedule.plan?.length ?? 1), id: \.self) { row($0) }
                }
            }
            .onAppear {
                openNumber = schedule.plan?.number(of: today)
                if let openNumber { scroll.scrollTo(openNumber, anchor: .top) }
            }
        }
        .font(.system(size: 12))
    }

    private func row(_ number: Int) -> some View {
        let day = (schedule.plan?.start ?? today).adding(days: number - 1)
        return ExpandableRow(id: number, openID: $openNumber, isHighlighted: day == today) {
            Text("\(number)")
                .fontWeight(.semibold)
                .monospacedDigit()
                .frame(width: 22, alignment: .trailing)
            Text(day.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
                .foregroundStyle(Palette.quiet)
                .frame(width: 88, alignment: .leading)
            Text(summary(number)).lineLimit(1)
            Spacer(minLength: 0)
        } details: {
            if schedule.dayTypes.count > 1 {
                SettingRow(name: Text("Day type")) { dayTypePicker(number) }
            }
            ForEach(schedule.topicColumns) { column in
                SettingRow(name: Text(verbatim: column.title)) { topicField(column.id, number: number) }
            }
        }
        .id(number)
    }

    /// The day type is named only when it is not the usual one.
    private func summary(_ number: Int) -> String {
        let day = schedule.plan?[number]
        let dayType = schedule.dayTypes.first { $0.id == day?.dayTypeID }?.name
        let topics = schedule.topicColumns.compactMap { day?.topics[$0.id] }
        return ([dayType].compactMap { $0 } + topics).joined(separator: " · ")
    }

    private func topicField(_ id: String, number: Int) -> some View {
        let text = Binding {
            schedule.plan?[number].topics[id] ?? ""
        } set: {
            schedule.plan?[number].topics[id] = $0.isEmpty ? nil : $0
        }
        return TextField("", text: text).textFieldStyle(.roundedBorder)
    }

    private func dayTypePicker(_ number: Int) -> some View {
        let usualID = schedule.dayTypes.first?.id ?? ""
        let selection = Binding {
            let id = schedule.plan?[number].dayTypeID
            return schedule.dayTypes.first { $0.id == id }?.id ?? usualID
        } set: { id in
            schedule.plan?[number].dayTypeID = id == usualID ? nil : id
        }
        return Picker("", selection: selection) {
            ForEach(schedule.dayTypes) { Text($0.name).tag($0.id) }
        }
        .labelsHidden()
        .fixedSize()
    }
}
