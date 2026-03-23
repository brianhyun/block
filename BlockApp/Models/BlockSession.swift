import Foundation

/// A focus session that blocks selected apps for a duration.
struct BlockSession: Codable, Identifiable {
    let id: UUID
    var name: String
    var startedAt: Date
    /// nil means "block until manually stopped"
    var endsAt: Date?
    /// Seconds the user must wait before they can end the session early
    var cooldownSeconds: Int

    var isExpired: Bool {
        guard let end = endsAt else { return false }
        return Date() >= end
    }

    var cooldownEndsAt: Date {
        startedAt.addingTimeInterval(TimeInterval(cooldownSeconds))
    }

    var isCooldownOver: Bool {
        Date() >= cooldownEndsAt
    }

    var remainingCooldown: TimeInterval {
        max(0, cooldownEndsAt.timeIntervalSinceNow)
    }

    init(
        id: UUID = .init(),
        name: String = "Focus Session",
        startedAt: Date = .now,
        duration: TimeInterval? = nil,
        cooldownSeconds: Int = 300
    ) {
        self.id = id
        self.name = name
        self.startedAt = startedAt
        self.endsAt = duration.map { startedAt.addingTimeInterval($0) }
        self.cooldownSeconds = cooldownSeconds
    }
}
