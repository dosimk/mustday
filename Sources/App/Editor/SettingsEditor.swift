import SwiftUI

/// The third tab.
struct SettingsEditor: View {
    @Binding var reminders: Reminders
    @Binding var window: Window

    var body: some View {
        Form {
            Section("Window on top of other apps") {
                slider(
                    "Transparency", $window.transparencyPercent, in: Window.transparencyRange, step: 5,
                    value: (Double(window.transparencyPercent) / 100).formatted(.percent))
                slider(
                    "Height of the big window", $window.visibleBlocks, in: Window.blocksRange, step: 1,
                    value: String(localized: "\(window.visibleBlocks) blocks"))
            }
            Section {
                Picker("Remind from", selection: $reminders.fromHour) { hours(0..<reminders.toHour) }
                Picker("Remind until", selection: $reminders.toHour) { hours((reminders.fromHour + 1)..<25) }
            } header: {
                Text("Must-do blocks")
            } footer: {
                Text("A block with a star that is not started is repeated every 5 minutes in these hours.")
                    .foregroundStyle(Palette.quiet)
            }
            Section("Sleep") {
                Toggle("Remind me to go to bed", isOn: isBedtimeOn)
                if let bedtime = reminders.bedtime {
                    LabeledContent("Time") {
                        TimePicker(
                            minutes: Binding {
                                bedtime
                            } set: {
                                reminders.bedtime = $0
                            })
                    }
                }
            }
            Section {
                Stepper(value: $reminders.awayMinutes, in: 5...180, step: 5) {
                    LabeledContent("Step away for", value: formatMinutes(reminders.awayMinutes))
                }
            } header: {
                Text("The cup button")
            } footer: {
                Text("Pauses the block and calls you back when this time is over.").foregroundStyle(
                    Palette.quiet)
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
    }

    private func slider(
        _ name: LocalizedStringKey, _ number: Binding<Int>, in range: ClosedRange<Int>, step: Int,
        value: String
    ) -> some View {
        LabeledContent(name) {
            // A step on the slider itself would draw a mark for every value.
            let position = Binding {
                Double(number.wrappedValue)
            } set: {
                number.wrappedValue = Int(($0 / Double(step)).rounded()) * step
            }
            Slider(value: position, in: Double(range.lowerBound)...Double(range.upperBound))
                .frame(width: 220)
            Text(value).monospacedDigit().frame(width: 76, alignment: .trailing)
        }
    }

    private var isBedtimeOn: Binding<Bool> {
        Binding {
            reminders.bedtime != nil
        } set: { isOn in
            reminders.bedtime = isOn ? 23 * 60 : nil
        }
    }

    private func hours(_ range: Range<Int>) -> some View {
        ForEach(range, id: \.self) { Text(verbatim: "\($0):00") }
    }
}
