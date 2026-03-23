import SwiftUI

struct ScheduleListView: View {
    @EnvironmentObject var manager: ScreenTimeManager
    @State private var showAddSchedule = false

    var body: some View {
        NavigationStack {
            List {
                if manager.schedules.isEmpty {
                    ContentUnavailableView(
                        "No Schedules",
                        systemImage: "calendar.badge.plus",
                        description: Text("Tap + to create a recurring block schedule.")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(manager.schedules) { schedule in
                        ScheduleRow(schedule: schedule)
                    }
                    .onDelete { offsets in
                        offsets.forEach { manager.removeSchedule(manager.schedules[$0]) }
                    }
                }
            }
            .navigationTitle("Schedules")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAddSchedule = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSchedule) {
                AddScheduleView()
            }
        }
    }
}

private struct ScheduleRow: View {
    @EnvironmentObject var manager: ScreenTimeManager
    let schedule: BlockSchedule

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(schedule.name).font(.headline)
                Text(schedule.timeRangeLabel).font(.subheadline).foregroundStyle(.secondary)
                Text(schedule.days.label).font(.caption).foregroundStyle(.tertiary)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { schedule.isEnabled },
                set: { _ in manager.toggleSchedule(schedule) }
            ))
            .labelsHidden()
        }
        .padding(.vertical, 4)
    }
}
