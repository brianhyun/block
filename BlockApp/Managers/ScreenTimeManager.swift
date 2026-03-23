import FamilyControls
import ManagedSettings
import DeviceActivity
import Foundation
import Combine

/// Central manager for all Screen Time / blocking logic.
/// Lives in the main app; extensions share data via App Group.
@MainActor
final class ScreenTimeManager: ObservableObject {
    static let shared = ScreenTimeManager()

    @Published var authorizationStatus: AuthorizationStatus = .notDetermined
    @Published var activeSession: BlockSession?
    @Published var schedules: [BlockSchedule] = []
    @Published var currentSelection = FamilyActivitySelection()

    private let store = ManagedSettingsStore()
    private let activityCenter = DeviceActivityCenter()
    private var sessionTimer: Timer?

    private init() {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
        activeSession = SharedDefaults.loadActiveSession()
        schedules = SharedDefaults.loadSchedules()
        if let saved = SharedDefaults.loadSelection() {
            currentSelection = saved
        }
        restoreSessionTimerIfNeeded()
    }

    // MARK: - Authorization

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authorizationStatus = AuthorizationCenter.shared.authorizationStatus
        } catch {
            print("[ScreenTime] Authorization error: \(error)")
        }
    }

    var isAuthorized: Bool {
        authorizationStatus == .approved
    }

    // MARK: - Immediate Sessions

    func startSession(name: String, duration: TimeInterval?, cooldown: Int) {
        let session = BlockSession(name: name, duration: duration, cooldownSeconds: cooldown)
        activeSession = session
        SharedDefaults.saveActiveSession(session)
        SharedDefaults.saveSelection(currentSelection)
        applyBlocking()
        if let end = session.endsAt {
            scheduleAutoEnd(at: end)
        }
    }

    func endSession(force: Bool = false) {
        guard let session = activeSession else { return }
        guard force || session.isCooldownOver else { return }
        cancelAutoEnd()
        activeSession = nil
        SharedDefaults.saveActiveSession(nil)
        // Only clear if no schedule is currently active
        if !isAnyScheduleCurrentlyActive() {
            removeBlocking()
        }
    }

    // MARK: - Schedules

    func addSchedule(_ schedule: BlockSchedule) {
        schedules.append(schedule)
        persist()
        if schedule.isEnabled {
            activateSchedule(schedule)
        }
    }

    func updateSchedule(_ schedule: BlockSchedule) {
        guard let idx = schedules.firstIndex(where: { $0.id == schedule.id }) else { return }
        let old = schedules[idx]
        schedules[idx] = schedule
        persist()
        deactivateSchedule(old)
        if schedule.isEnabled {
            activateSchedule(schedule)
        }
    }

    func removeSchedule(_ schedule: BlockSchedule) {
        deactivateSchedule(schedule)
        schedules.removeAll { $0.id == schedule.id }
        persist()
    }

    func toggleSchedule(_ schedule: BlockSchedule) {
        var updated = schedule
        updated.isEnabled.toggle()
        updateSchedule(updated)
    }

    // MARK: - Private: ManagedSettings

    private func applyBlocking() {
        store.application.blockedApplications = currentSelection.applicationTokens
        store.webContent.blockedByFilter = .specific(currentSelection.webDomainTokens)
    }

    private func removeBlocking() {
        store.clearAllSettings()
    }

    // MARK: - Private: DeviceActivity scheduling

    /// Each schedule is registered as a DeviceActivity with a matching name.
    /// The DeviceActivityMonitor extension reads the saved selection and
    /// applies/removes blocking when the schedule interval fires.
    private func activateSchedule(_ schedule: BlockSchedule) {
        let name = activityName(for: schedule)
        let deviceSchedule = DeviceActivitySchedule(
            intervalStart: schedule.startComponents,
            intervalEnd: schedule.endComponents,
            repeats: true
        )
        do {
            try activityCenter.startMonitoring(name, during: deviceSchedule)
        } catch {
            print("[ScreenTime] Failed to start schedule monitoring: \(error)")
        }
    }

    private func deactivateSchedule(_ schedule: BlockSchedule) {
        activityCenter.stopMonitoring([activityName(for: schedule)])
    }

    private func activityName(for schedule: BlockSchedule) -> DeviceActivityName {
        DeviceActivityName("schedule-\(schedule.id.uuidString)")
    }

    // MARK: - Private: auto-end timer

    private func scheduleAutoEnd(at date: Date) {
        sessionTimer?.invalidate()
        let interval = date.timeIntervalSinceNow
        guard interval > 0 else { endSession(force: true); return }
        sessionTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.endSession(force: true) }
        }
    }

    private func cancelAutoEnd() {
        sessionTimer?.invalidate()
        sessionTimer = nil
    }

    private func restoreSessionTimerIfNeeded() {
        guard let session = activeSession else { return }
        if session.isExpired {
            endSession(force: true)
        } else if let end = session.endsAt {
            applyBlocking()
            scheduleAutoEnd(at: end)
        } else {
            applyBlocking()
        }
    }

    // MARK: - Private: schedule conflict check

    func isAnyScheduleCurrentlyActive() -> Bool {
        let now = Calendar.current.dateComponents([.hour, .minute, .weekday], from: Date())
        guard let nowHour = now.hour, let nowMinute = now.minute, let nowWeekday = now.weekday else { return false }
        let nowTotal = nowHour * 60 + nowMinute
        return schedules.contains { schedule in
            guard schedule.isEnabled else { return false }
            guard schedule.days.calendarWeekdayNumbers.contains(nowWeekday) else { return false }
            let startTotal = schedule.startHour * 60 + schedule.startMinute
            let endTotal   = schedule.endHour * 60 + schedule.endMinute
            if startTotal < endTotal {
                return nowTotal >= startTotal && nowTotal < endTotal
            } else {
                // overnight schedule
                return nowTotal >= startTotal || nowTotal < endTotal
            }
        }
    }

    // MARK: - Persistence

    private func persist() {
        SharedDefaults.saveSchedules(schedules)
    }
}
