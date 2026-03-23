import DeviceActivity
import ManagedSettings
import FamilyControls
import Foundation

/// This extension is called by the OS when a DeviceActivitySchedule
/// interval starts or ends. It applies / removes blocking independently
/// of whether the main app is running.
class DeviceActivityMonitorExtension: DeviceActivityMonitor {

    private let store = ManagedSettingsStore()

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        applyBlocking()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        // Only clear blocking if there is no active immediate session
        if SharedDefaults.loadActiveSession() == nil {
            store.clearAllSettings()
        }
    }

    // MARK: - Private

    private func applyBlocking() {
        guard let selection = SharedDefaults.loadSelection() else { return }
        store.application.blockedApplications = selection.applicationTokens
        store.webContent.blockedByFilter = .specific(selection.webDomainTokens)
    }
}
