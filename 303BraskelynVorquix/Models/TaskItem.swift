import Foundation

struct TaskItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var notes: String
    var category: String
    var priority: TaskPriority
    var dueDate: Date
    var isCompleted: Bool
    var createdAt: Date
    var completedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, title, notes, category, priority, dueDate, isCompleted, createdAt, completedAt
    }

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        category: String,
        priority: TaskPriority,
        dueDate: Date,
        isCompleted: Bool = false,
        createdAt: Date = Date(),
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.category = category
        self.priority = priority
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.completedAt = completedAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        notes = try c.decodeIfPresent(String.self, forKey: .notes) ?? ""
        category = try c.decode(String.self, forKey: .category)
        priority = try c.decode(TaskPriority.self, forKey: .priority)
        dueDate = try c.decode(Date.self, forKey: .dueDate)
        isCompleted = try c.decode(Bool.self, forKey: .isCompleted)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        completedAt = try c.decodeIfPresent(Date.self, forKey: .completedAt)
    }
}

enum TaskPriority: String, Codable, CaseIterable, Identifiable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var id: String { rawValue }

    var sortOrder: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }
}

enum TaskFilter: String, CaseIterable, Identifiable {
    case today = "Today"
    case overdue = "Overdue"
    case upcoming = "Upcoming"
    case all = "All"
    case completed = "Done"

    var id: String { rawValue }
}

enum FocusModePreset: String, CaseIterable, Identifiable, Codable {
    case classic = "Classic"
    case deepWork = "Deep Work"
    case quickSprint = "Quick Sprint"

    var id: String { rawValue }

    var focusSeconds: Int {
        switch self {
        case .classic: return 25 * 60
        case .deepWork: return 45 * 60
        case .quickSprint: return 15 * 60
        }
    }

    var breakSeconds: Int {
        switch self {
        case .classic: return 5 * 60
        case .deepWork: return 10 * 60
        case .quickSprint: return 3 * 60
        }
    }

    var hasTickSound: Bool {
        switch self {
        case .classic: return false
        case .deepWork: return true
        case .quickSprint: return true
        }
    }

    var subtitle: String {
        switch self {
        case .classic: return "25 / 5"
        case .deepWork: return "45 / 10 · tick"
        case .quickSprint: return "15 / 3 · tick"
        }
    }
}
