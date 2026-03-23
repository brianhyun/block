import SwiftUI

struct SessionSetupView: View {
    @EnvironmentObject var manager: ScreenTimeManager
    @Environment(\.dismiss) private var dismiss

    @State private var name = "Focus Session"
    @State private var hasDuration = true
    @State private var durationHours = 0
    @State private var durationMinutes = 25
    @State private var cooldownMinutes = 5

    private var duration: TimeInterval? {
        guard hasDuration else { return nil }
        let total = durationHours * 3600 + durationMinutes * 60
        return total > 0 ? TimeInterval(total) : nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Session Name") {
                    TextField("Name", text: $name)
                }

                Section {
                    Toggle("Set a duration", isOn: $hasDuration)
                    if hasDuration {
                        HStack {
                            Picker("Hours", selection: $durationHours) {
                                ForEach(0..<24) { Text("\($0)h").tag($0) }
                            }
                            .pickerStyle(.wheel)
                            .frame(maxWidth: .infinity)

                            Picker("Minutes", selection: $durationMinutes) {
                                ForEach([5, 10, 15, 20, 25, 30, 45, 60]) {
                                    Text("\($0)m").tag($0)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(maxWidth: .infinity)
                        }
                        .frame(height: 100)
                    }
                } header: {
                    Text("Duration")
                } footer: {
                    Text(hasDuration ? "Session ends automatically after the chosen time." :
                         "Session runs until you manually end it.")
                }

                Section {
                    Picker("Cooldown before early exit", selection: $cooldownMinutes) {
                        Text("None").tag(0)
                        ForEach([1, 2, 5, 10, 15, 20, 30], id: \.self) {
                            Text("\($0) min").tag($0)
                        }
                    }
                } header: {
                    Text("Anti-bypass Cooldown")
                } footer: {
                    Text("You must wait this long before you can end the session early without a PIN.")
                }

                Section {
                    let appCount = manager.currentSelection.applicationTokens.count
                    if appCount == 0 {
                        Label("No apps selected — go to Home to pick apps first.", systemImage: "exclamationmark.circle")
                            .foregroundStyle(.orange)
                            .font(.footnote)
                    } else {
                        Label("\(appCount) app\(appCount == 1 ? "" : "s") will be blocked", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.footnote)
                    }
                } header: {
                    Text("Apps")
                }
            }
            .navigationTitle("New Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        manager.startSession(
                            name: name,
                            duration: duration,
                            cooldown: cooldownMinutes * 60
                        )
                        dismiss()
                    }
                    .bold()
                    .disabled(manager.currentSelection.applicationTokens.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
