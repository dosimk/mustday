import SwiftUI

struct PillStyle: ButtonStyle {
    var isSelected = false

    func makeBody(configuration: Configuration) -> some View {
        let color = isSelected ? Palette.accent[0].opacity(0.2) : Palette.surface
        configuration.label
            .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
            .lineLimit(1)
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background(color, in: Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Capsule())
    }
}

/// The "…" button with rare actions.
struct MoreMenu<Items: View>: View {
    @ViewBuilder let items: Items

    var body: some View {
        Menu {
            items
        } label: {
            Image(systemName: "ellipsis").frame(height: 14)
        }
        .menuStyle(.button)
        .buttonStyle(PillStyle())
        .menuIndicator(.hidden)
        .fixedSize()
    }
}

/// A short row. A click opens its settings under it and closes the other rows.
struct ExpandableRow<ID: Equatable, Title: View, Details: View>: View {
    let id: ID
    @Binding var openID: ID?
    var isHighlighted = false
    @ViewBuilder let title: Title
    @ViewBuilder let details: Details

    private var isOpen: Bool { openID == id }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                title
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Palette.faint)
                    .rotationEffect(.degrees(isOpen ? 90 : 0))
            }
            .frame(height: 38)
            .contentShape(Rectangle())
            .onTapGesture(perform: toggle)
            .accessibilityAddTraits(.isButton)
            if isOpen {
                VStack(alignment: .leading, spacing: 9) { details }
                    .padding(.top, 4)
                    .padding(.bottom, 14)
            }
        }
        .padding(.horizontal, 12)
        .background(color, in: RoundedRectangle(cornerRadius: 10))
    }

    private var color: Color {
        isHighlighted ? Palette.accent[0].opacity(0.14) : Palette.surface
    }

    private func toggle() {
        // A number field keeps its new value only when it loses the focus.
        NSApp.keyWindow?.makeFirstResponder(nil)
        openID = isOpen ? nil : id
    }
}

/// A setting inside an open row: its name on the left, the control on the right.
struct SettingRow<Control: View>: View {
    let name: Text
    @ViewBuilder let control: Control

    var body: some View {
        HStack(spacing: 12) {
            name.foregroundStyle(Palette.quiet).lineLimit(1).frame(width: 170, alignment: .leading)
            control
            Spacer(minLength: 0)
        }
        .frame(minHeight: 22)
    }
}

/// Minutes can be typed or changed with the arrows.
struct MinutesField: View {
    @Binding var minutes: Int
    let range: ClosedRange<Int>

    var body: some View {
        let limited = Binding {
            minutes
        } set: {
            minutes = min(max($0, range.lowerBound), range.upperBound)
        }
        HStack(spacing: 6) {
            TextField("", value: limited, format: .number)
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.trailing)
                .frame(width: 52)
            Stepper("", value: limited, in: range, step: 5).labelsHidden()
            Text("min").foregroundStyle(Palette.quiet)
        }
    }
}

/// Picks a time of day stored as minutes from midnight.
struct TimePicker: View {
    @Binding var minutes: Int

    var body: some View {
        DatePicker("", selection: date, displayedComponents: .hourAndMinute)
            .labelsHidden()
            .fixedSize()
    }

    private var date: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now)
                ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
    }
}
