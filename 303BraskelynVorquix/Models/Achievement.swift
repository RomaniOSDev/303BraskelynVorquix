import Foundation

struct AchievementDefinition: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let requirement: (AppStatsSnapshot) -> Bool

    static func == (lhs: AchievementDefinition, rhs: AchievementDefinition) -> Bool {
        lhs.id == rhs.id
    }

    static let all: [AchievementDefinition] = [
        AchievementDefinition(
            id: "first_steps",
            title: "First Steps",
            subtitle: "Complete your first task",
            icon: "flag.fill"
        ) { $0.tasksCompleted >= 1 },
        AchievementDefinition(
            id: "focus_initiate",
            title: "Focus Initiate",
            subtitle: "Finish your first focus session",
            icon: "bolt.fill"
        ) { $0.focusSessionsCompleted >= 1 },
        AchievementDefinition(
            id: "habit_beginner",
            title: "Habit Beginner",
            subtitle: "Log your first habit check-in",
            icon: "leaf.fill"
        ) { $0.habitCheckIns >= 1 },
        AchievementDefinition(
            id: "task_handler",
            title: "Task Handler",
            subtitle: "Complete 10 tasks",
            icon: "checklist"
        ) { $0.tasksCompleted >= 10 },
        AchievementDefinition(
            id: "focus_50_min",
            title: "+50 Focus Minutes",
            subtitle: "Accumulate 50 minutes of focus",
            icon: "timer"
        ) { $0.totalFocusMinutes >= 50 },
        AchievementDefinition(
            id: "consistency_seeker",
            title: "Consistency Seeker",
            subtitle: "Reach a 7-day habit streak",
            icon: "flame.fill"
        ) { $0.longestStreak >= 7 },
        AchievementDefinition(
            id: "sessions_25",
            title: "+25 Sessions",
            subtitle: "Complete 25 focus sessions",
            icon: "chart.bar.fill"
        ) { $0.focusSessionsCompleted >= 25 },
        AchievementDefinition(
            id: "habit_50",
            title: "+50 Habit Check-Ins",
            subtitle: "Log 50 habit check-ins",
            icon: "star.fill"
        ) { $0.habitCheckIns >= 50 }
    ]
}

struct AppStatsSnapshot {
    var tasksCompleted: Int
    var focusSessionsCompleted: Int
    var habitCheckIns: Int
    var totalFocusMinutes: Int
    var longestStreak: Int
}

struct AchievementBannerItem: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
}

extension Notification.Name {
    static let dataReset = Notification.Name("dataReset")
    static let deviceDidShake = Notification.Name("deviceDidShake")
}
