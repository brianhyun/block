import SwiftUI

struct AddScheduleView: View {
    @EnvironmentObject var manager: ScreenTimeManager
    @Environment(\.dismiss) private var dismiss

    @State private var name = "Work Hours"
    @State private var startTime = Calendar.current.date(from: DateComponents(hour: 9, minute: 0))!
    @State private var endTime   = Calendar.current.date(from: DateComponents(hour: 17, minute: 0))!
    @State private var selectedDays: Weekdays = .weekdays

    private let dayOptions: [(String, Weekdays)] = [
        ("Every Day", .every),
        ("Weekdays",  .weekdays),
        ("Weekends",  .weekend),
        ("Custom",    [])
    ]

    private let individualDays: [(String, Weekdays)] = [
        ("Sun", .sunday), ("Mon", .monday), ("Tue", .tuesday),
        ("Wed", .wednesday), ("Thu", .thursday), ("Fri", .friday), ("Sat", .saturday)
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Schedule Name", text: $name)
                }

                Section("Time Range") {
                    DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                    DatePicker("End",   selection: $endTime,   displayedComponents: .hourAndMinute)
                }

                Section("Repeat") {
                    // Quick presets
                    Picker("Preset", selection: Binding(
                        get: { presetMatch() },
                        set: { apply(preset: $0) }
                    )) {
                        ForEach(dayOptions, id: \.0) { label, _ in
                            Text(label).tag(label)
                        }
                    }
                    .pickerStyle(.segmented)

                    // Individual day toggles
                    LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 7), spacing: 8) {
                        ForEach(individualDays, id: \.0) { label, day in
                            DayButton(label: label, isOn: selectedDays.contains(day)) {
                                if selectedDays.contains(day) {
                                    selectedDays.remove(day)
                                } else {
                                    selectedDays.insert(day)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section {
                    let appCount = manager.currentSelection.applicationTokens.count
                    if appCount == 0 {
                        Label("No apps selected — pick apps on the Home tab first.", systemImage: "exclamationmark.circle")
                            .foregroundStyle(.orange)
                            .font(.footnote)
                    } else {
                        Label("\(appCount) app\(appCount == 1 ? "" : "s") will be blocked", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.footnote)
                    }
                } header: { Text("Apps") }
            }
            .navigationTitle("New Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let cal = Calendar.current
                        let sc = BlockSchedule(
                            name: name,
                            startHour:   cal.component(.hour,   from: startTime),
                            startMinute: cal.component(.minute, from: startTime),
                            endHour:     cal.component(.hour,   from: endTime),
                            endMinute:   cal.component(.minute, from: endTime),
                            days: selectedDays.isEmpty ? .every : selectedDays
                        )
                        manager.addSchedule(sc)
                        dismiss()
                    }
                    .bold()
                    .disabled(selectedDays.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func presetMatch() -> String {
        for (label, days) in dayOptions where days == selectedDays { return label }
        return "Custom"
    }

    private func apply(preset: String) {
        switch preset {
        case "Every Day": selectedDays = .every
        case "Weekdays":  selectedDays = .weekdays
        case "Weekends":  selectedDays = .weekend
        default: break
        }
    }
}

private struct DayButton: View {
    let label: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption2.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(isOn ? Color.indigo : Color.secondary.opacity(0.15))
                .foregroundStyle(isOn ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
    }
}
