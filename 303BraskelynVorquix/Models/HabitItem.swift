import Foundation

struct HabitItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var icon: String
    var checkIns: [String]
    var createdAt: Date
    var reminderEnabled: Bool
    var reminderHour: Int
    var reminderMinute: Int

    enum CodingKeys: String, CodingKey {
        case id, title, icon, checkIns, createdAt, reminderEnabled, reminderHour, reminderMinute
    }

    init(
        id: UUID = UUID(),
        title: String,
        icon: String = "star.fill",
        checkIns: [String] = [],
        createdAt: Date = Date(),
        reminderEnabled: Bool = false,
        reminderHour: Int = 9,
        reminderMinute: Int = 0
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.checkIns = checkIns
        self.createdAt = createdAt
        self.reminderEnabled = reminderEnabled
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        icon = try c.decodeIfPresent(String.self, forKey: .icon) ?? "star.fill"
        checkIns = try c.decodeIfPresent([String].self, forKey: .checkIns) ?? []
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        reminderEnabled = try c.decodeIfPresent(Bool.self, forKey: .reminderEnabled) ?? false
        reminderHour = try c.decodeIfPresent(Int.self, forKey: .reminderHour) ?? 9
        reminderMinute = try c.decodeIfPresent(Int.self, forKey: .reminderMinute) ?? 0
    }

    func isChecked(on date: Date, calendar: Calendar = .current) -> Bool {
        let key = Self.dayKey(for: date, calendar: calendar)
        return checkIns.contains(key)
    }

    func isCovered(on date: Date, frozenDays: Set<String>, calendar: Calendar = .current) -> Bool {
        let key = Self.dayKey(for: date, calendar: calendar)
        return checkIns.contains(key) || frozenDays.contains(key)
    }

    func currentStreak(frozenDays: Set<String> = [], calendar: Calendar = .current) -> Int {
        var streak = 0
        var day = calendar.startOfDay(for: Date())
        if !isCovered(on: day, frozenDays: frozenDays, calendar: calendar) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        while isCovered(on: day, frozenDays: frozenDays, calendar: calendar) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }

    var currentStreak: Int {
        currentStreak(frozenDays: [])
    }

    static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        let y = comps.year ?? 0
        let m = comps.month ?? 0
        let d = comps.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    static func weekKey(for date: Date = Date(), calendar: Calendar = .current) -> String {
        let comps = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return String(format: "%04d-W%02d", comps.yearForWeekOfYear ?? 0, comps.weekOfYear ?? 0)
    }
}

struct FocusSessionRecord: Identifiable, Codable, Equatable {
    var id: UUID
    var startedAt: Date
    var durationSeconds: Int
    var kind: FocusSessionKind

    init(
        id: UUID = UUID(),
        startedAt: Date = Date(),
        durationSeconds: Int,
        kind: FocusSessionKind
    ) {
        self.id = id
        self.startedAt = startedAt
        self.durationSeconds = durationSeconds
        self.kind = kind
    }
}

enum FocusSessionKind: String, Codable {
    case focus
    case breakTime = "break"
}

enum UndoAction: Equatable {
    case taskToggle(taskID: UUID, wasCompleted: Bool, previousCompletedAt: Date?)
    case habitToggle(habitID: UUID, dayKey: String, wasChecked: Bool)
}
