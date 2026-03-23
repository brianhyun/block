import Foundation

/// Days of the week for recurring schedules.
struct Weekdays: OptionSet, Codable {
    let rawValue: Int
    static let sunday    = Weekdays(rawValue: 1 << 0)
    static let monday    = Weekdays(rawValue: 1 << 1)
    static let tuesday   = Weekdays(rawValue: 1 << 2)
    static let wednesday = Weekdays(rawValue: 1 << 3)
    static let thursday  = Weekdays(rawValue: 1 << 4)
    static let friday    = Weekdays(rawValue: 1 << 5)
    static let saturday  = Weekdays(rawValue: 1 << 6)

    static let weekdays: Weekdays = [.monday, .tuesday, .wednesday, .thursday, .friday]
    static let weekend: Weekdays  = [.saturday, .sunday]
    static let every: Weekdays    = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]

    var calendarWeekdayNumbers: [Int] {
        // Calendar weekday: 1 = Sunday … 7 = Saturday
        var result: [Int] = []
        let map: [(Weekdays, Int)] = [
            (.sunday, 1), (.monday, 2), (.tuesday, 3),
            (.wednesday, 4), (.thursday, 5), (.friday, 6), (.saturday, 7)
        ]
        for (day, num) in map where contains(day) {
            result.append(num)
        }
        return result
    }

    var label: String {
        switch self {
        case .weekdays: return "Weekdays"
        case .weekend:  return "Weekends"
        case .every:    return "Every day"
        default:
            let names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
            let bits: [Weekdays] = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
            return bits.enumerated()
                .filter { contains($0.element) }
                .map { names[$0.offset] }
                .joined(separator: ", ")
        }
    }
}

/// A recurring daily schedule that blocks apps between two times.
struct BlockSchedule: Codable, Identifiable {
    let id: UUID
    var name: String
    var isEnabled: Bool
    /// Hour + minute for start (stored as DateComponents)
    var startHour: Int
    var startMinute: Int
    var endHour: Int
    var endMinute: Int
    var days: Weekdays

    var startComponents: DateComponents {
        DateComponents(hour: startHour, minute: startMinute)
    }

    var endComponents: DateComponents {
        DateComponents(hour: endHour, minute: endMinute)
    }

    var timeRangeLabel: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "h:mm a"
        let start = Calendar.current.date(from: startComponents) ?? .now
        let end   = Calendar.current.date(from: endComponents) ?? .now
        return "\(fmt.string(from: start)) – \(fmt.string(from: end))"
    }

    init(
        id: UUID = .init(),
        name: String = "New Schedule",
        isEnabled: Bool = true,
        startHour: Int = 9,
        startMinute: Int = 0,
        endHour: Int = 17,
        endMinute: Int = 0,
        days: Weekdays = .weekdays
    ) {
        self.id = id
        self.name = name
        self.isEnabled = isEnabled
        self.startHour = startHour
        self.startMinute = startMinute
        self.endHour = endHour
        self.endMinute = endMinute
        self.days = days
    }
}
