import SwiftUI

/// The second tab: a plan for a period, one row per day.
struct PlanEditor: View {
    @Binding var schedule: Schedule
    let today: CalendarDay
    @State private var isDeleting = false
    @State private var message: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let plan = schedule.plan {
                header(plan)
                if let message {
                    Text(message).font(.system(size: 11)).foregroundStyle(Palette.urgent[0])
                }
                PlanDays(schedule: $schedule, today: today)
                if schedule.topicColumns.isEmpty { noColumns }
            } else {
                noPlan
            }
        }
        .padding(16)
        .confirmationDialog("Delete the plan with its topics?", isPresented: $isDeleting) {
            Button("Delete", role: .destructive) { schedule.plan = nil }
        }
    }

    private var noPlan: some View {
        ContentUnavailableView {
            Label("No plan", systemImage: "calendar")
        } description: {
            Text(
                "A plan gives every day its own topics, for example three weeks before an exam. Without it every day is the same."
            )
        } actions: {
            Button("Make a plan") { schedule.plan = Plan(start: today, length: 14) }
        }
    }

    private var noColumns: some View {
        Text("Turn on “New topic every day” for a block on the “My day” tab, and it appears here.")
            .font(.system(size: 12))
            .foregroundStyle(Palette.quiet)
    }

    private func header(_ plan: Plan) -> some View {
        HStack(spacing: 8) {
            Text("From").foregroundStyle(Palette.quiet)
            datePicker(plan.start) { schedule.plan?.start = $0 }
            Text("to").foregroundStyle(Palette.quiet)
            datePicker(plan.end, from: plan.start) { schedule.plan?.length = plan.start.days(until: $0) + 1 }
            Text("Days: \(plan.length)").foregroundStyle(Palette.quiet)
            Spacer()
            MoreMenu {
                Button("Paste topics from a copied table", action: paste)
                Button("Delete the plan…", role: .destructive) { isDeleting = true }
            }
        }
        .buttonStyle(PillStyle())
        .font(.system(size: 12))
    }

    private func datePicker(
        _ day: CalendarDay, from first: CalendarDay? = nil, set: @escaping (CalendarDay) -> Void
    ) -> some View {
        let date = Binding {
            day.date
        } set: {
            set(CalendarDay($0))
        }
        // Two years are enough for any plan and keep the table fast.
        let range = first.map { $0.date...$0.adding(days: 730).date } ?? Date.distantPast...Date.distantFuture
        return DatePicker("", selection: date, in: range, displayedComponents: .date)
            .labelsHidden()
            .fixedSize()
    }

    private func paste() {
        let text = NSPasteboard.general.string(forType: .string) ?? ""
        guard let table = TopicTable(text, columns: schedule.topicColumns) else {
            message = wrongTable
            return
        }
        message = nil
        schedule.fillPlan(from: table)
    }

    private var wrongTable: String {
        let titles = schedule.topicColumns.map(\.title).joined(separator: ", ")
        return String(localized: "No table found. Its first row needs block names: \(titles)")
    }
}
