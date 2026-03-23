import Foundation
import FamilyControls

/// Keys and helpers for App Group shared storage.
/// Both the main app and the DeviceActivityMonitor extension read/write here.
enum SharedDefaults {
    static let suiteName = "group.com.yourteam.blockapp"

    private static var store: UserDefaults {
        UserDefaults(suiteName: suiteName)!
    }

    // MARK: - Active session selection (encoded FamilyActivitySelection)

    static func saveSelection(_ selection: FamilyActivitySelection) {
        let data = try? JSONEncoder().encode(selection)
        store.set(data, forKey: "activeSelection")
    }

    static func loadSelection() -> FamilyActivitySelection? {
        guard let data = store.data(forKey: "activeSelection") else { return nil }
        return try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    // MARK: - Schedules

    static func saveSchedules(_ schedules: [BlockSchedule]) {
        let data = try? JSONEncoder().encode(schedules)
        store.set(data, forKey: "schedules")
    }

    static func loadSchedules() -> [BlockSchedule] {
        guard let data = store.data(forKey: "schedules") else { return [] }
        return (try? JSONDecoder().decode([BlockSchedule].self, from: data)) ?? []
    }

    // MARK: - Active session metadata

    static func saveActiveSession(_ session: BlockSession?) {
        let data = try? JSONEncoder().encode(session)
        store.set(data, forKey: "activeSession")
    }

    static func loadActiveSession() -> BlockSession? {
        guard let data = store.data(forKey: "activeSession") else { return nil }
        return try? JSONDecoder().decode(BlockSession.self, from: data)
    }
}
