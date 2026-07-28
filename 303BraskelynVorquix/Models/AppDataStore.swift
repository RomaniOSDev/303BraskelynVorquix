import Foundation
import Combine

final class AppDataStore: ObservableObject {
    static let shared = AppDataStore()

    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private enum Keys {
        static let hasSeenOnboarding = "hasSeenOnboarding"
        static let tasks = "tasks"
        static let habits = "habits"
        static let focusSessions = "focusSessions"
        static let unlockedAchievements = "unlockedAchievements"
        static let focusDuration = "focusDurationSeconds"
        static let breakDuration = "breakDurationSeconds"
        static let tasksCompleted = "tasksCompletedCount"
        static let focusSessionsCompleted = "focusSessionsCompletedCount"
        static let habitCheckIns = "habitCheckInsCount"
        static let totalFocusSeconds = "totalFocusSeconds"
        static let longestStreak = "longestStreak"
        static let soundEnabled = "soundEnabled"
        static let hapticsEnabled = "hapticsEnabled"
        static let focusMode = "focusModePreset"
        static let dailyFocusGoal = "dailyFocusGoalMinutes"
        static let frozenDays = "streakFrozenDays"
        static let streakFreezeWeek = "streakFreezeWeekKey"
        static let lastWeeklyReviewWeek = "lastWeeklyReviewWeek"
    }

    @Published var hasSeenOnboarding: Bool {
        didSet { defaults.set(hasSeenOnboarding, forKey: Keys.hasSeenOnboarding) }
    }

    @Published var tasks: [TaskItem] = [] {
        didSet { persist(tasks, key: Keys.tasks) }
    }

    @Published var habits: [HabitItem] = [] {
        didSet {
            persist(habits, key: Keys.habits)
            HabitReminderScheduler.reschedule(habits: habits)
        }
    }

    @Published var focusSessions: [FocusSessionRecord] = [] {
        didSet { persist(focusSessions, key: Keys.focusSessions) }
    }

    @Published var unlockedAchievementIDs: Set<String> = [] {
        didSet {
            defaults.set(Array(unlockedAchievementIDs), forKey: Keys.unlockedAchievements)
        }
    }

    @Published var focusDurationSeconds: Int {
        didSet { defaults.set(focusDurationSeconds, forKey: Keys.focusDuration) }
    }

    @Published var breakDurationSeconds: Int {
        didSet { defaults.set(breakDurationSeconds, forKey: Keys.breakDuration) }
    }

    @Published var focusMode: FocusModePreset {
        didSet {
            defaults.set(focusMode.rawValue, forKey: Keys.focusMode)
            focusDurationSeconds = focusMode.focusSeconds
            breakDurationSeconds = focusMode.breakSeconds
        }
    }

    @Published var dailyFocusGoalMinutes: Int {
        didSet { defaults.set(dailyFocusGoalMinutes, forKey: Keys.dailyFocusGoal) }
    }

    @Published var tasksCompleted: Int {
        didSet { defaults.set(tasksCompleted, forKey: Keys.tasksCompleted) }
    }

    @Published var focusSessionsCompleted: Int {
        didSet { defaults.set(focusSessionsCompleted, forKey: Keys.focusSessionsCompleted) }
    }

    @Published var habitCheckIns: Int {
        didSet { defaults.set(habitCheckIns, forKey: Keys.habitCheckIns) }
    }

    @Published var totalFocusSeconds: Int {
        didSet { defaults.set(totalFocusSeconds, forKey: Keys.totalFocusSeconds) }
    }

    @Published var longestStreak: Int {
        didSet { defaults.set(longestStreak, forKey: Keys.longestStreak) }
    }

    @Published var soundEnabled: Bool {
        didSet { defaults.set(soundEnabled, forKey: Keys.soundEnabled) }
    }

    @Published var hapticsEnabled: Bool {
        didSet { defaults.set(hapticsEnabled, forKey: Keys.hapticsEnabled) }
    }

    @Published var frozenDayKeys: Set<String> = [] {
        didSet { defaults.set(Array(frozenDayKeys), forKey: Keys.frozenDays) }
    }

    @Published var streakFreezeWeekKey: String {
        didSet { defaults.set(streakFreezeWeekKey, forKey: Keys.streakFreezeWeek) }
    }

    @Published var lastWeeklyReviewWeek: String {
        didSet { defaults.set(lastWeeklyReviewWeek, forKey: Keys.lastWeeklyReviewWeek) }
    }

    @Published var bannerQueue: [AchievementBannerItem] = []
    @Published var currentBanner: AchievementBannerItem?
    @Published var undoStack: [UndoAction] = []
    @Published var undoToastMessage: String?

    var totalFocusMinutes: Int {
        totalFocusSeconds / 60
    }

    var todayFocusMinutes: Int {
        let calendar = Calendar.current
        return focusSessions
            .filter { $0.kind == .focus && calendar.isDateInToday($0.startedAt) }
            .reduce(0) { $0 + $1.durationSeconds } / 60
    }

    var dailyGoalProgress: Double {
        guard dailyFocusGoalMinutes > 0 else { return 0 }
        return min(1, Double(todayFocusMinutes) / Double(dailyFocusGoalMinutes))
    }

    var canUseStreakFreeze: Bool {
        streakFreezeWeekKey != HabitItem.weekKey()
    }

    var shouldShowWeeklyReview: Bool {
        let week = HabitItem.weekKey()
        guard lastWeeklyReviewWeek != week else { return false }
        // Show from Friday onward, or any day if user opens manually — auto on weekend.
        let weekday = Calendar.current.component(.weekday, from: Date())
        return weekday == 1 || weekday == 7 // Sunday or Saturday
    }

    var statsSnapshot: AppStatsSnapshot {
        AppStatsSnapshot(
            tasksCompleted: tasksCompleted,
            focusSessionsCompleted: focusSessionsCompleted,
            habitCheckIns: habitCheckIns,
            totalFocusMinutes: totalFocusMinutes,
            longestStreak: longestStreak
        )
    }

    private init() {
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        focusDurationSeconds = defaults.object(forKey: Keys.focusDuration) as? Int ?? 1500
        breakDurationSeconds = defaults.object(forKey: Keys.breakDuration) as? Int ?? 300
        if let raw = defaults.string(forKey: Keys.focusMode),
           let mode = FocusModePreset(rawValue: raw) {
            focusMode = mode
        } else {
            focusMode = .classic
        }
        dailyFocusGoalMinutes = defaults.object(forKey: Keys.dailyFocusGoal) as? Int ?? 60
        tasksCompleted = defaults.integer(forKey: Keys.tasksCompleted)
        focusSessionsCompleted = defaults.integer(forKey: Keys.focusSessionsCompleted)
        habitCheckIns = defaults.integer(forKey: Keys.habitCheckIns)
        totalFocusSeconds = defaults.integer(forKey: Keys.totalFocusSeconds)
        longestStreak = defaults.integer(forKey: Keys.longestStreak)
        soundEnabled = defaults.object(forKey: Keys.soundEnabled) as? Bool ?? true
        hapticsEnabled = defaults.object(forKey: Keys.hapticsEnabled) as? Bool ?? true
        streakFreezeWeekKey = defaults.string(forKey: Keys.streakFreezeWeek) ?? ""
        lastWeeklyReviewWeek = defaults.string(forKey: Keys.lastWeeklyReviewWeek) ?? ""

        if let frozen = defaults.array(forKey: Keys.frozenDays) as? [String] {
            frozenDayKeys = Set(frozen)
        }

        tasks = load([TaskItem].self, key: Keys.tasks) ?? []
        habits = load([HabitItem].self, key: Keys.habits) ?? []
        focusSessions = load([FocusSessionRecord].self, key: Keys.focusSessions) ?? []

        if let ids = defaults.array(forKey: Keys.unlockedAchievements) as? [String] {
            unlockedAchievementIDs = Set(ids)
        }

        HabitReminderScheduler.reschedule(habits: habits)
    }

    func completeOnboarding() {
        hasSeenOnboarding = true
        HapticPlayer.success()
        SoundPlayer.success()
    }

    func applyFocusMode(_ mode: FocusModePreset) {
        focusMode = mode
        HapticPlayer.selection()
        SoundPlayer.tap()
    }

    func setFocusDurationMinutes(_ minutes: Int) {
        focusDurationSeconds = minutes * 60
        HapticPlayer.selection()
        SoundPlayer.tap()
    }

    func setBreakDurationMinutes(_ minutes: Int) {
        breakDurationSeconds = minutes * 60
        HapticPlayer.selection()
        SoundPlayer.tap()
    }

    // MARK: - Tasks

    func addTask(title: String, notes: String, category: String, priority: TaskPriority, dueDate: Date) {
        let item = TaskItem(title: title, notes: notes, category: category, priority: priority, dueDate: dueDate)
        tasks.insert(item, at: 0)
        HapticPlayer.medium()
        SoundPlayer.tap()
    }

    func toggleTaskCompleted(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        let wasCompleted = tasks[index].isCompleted
        let previousCompletedAt = tasks[index].completedAt
        pushUndo(.taskToggle(taskID: task.id, wasCompleted: wasCompleted, previousCompletedAt: previousCompletedAt))

        tasks[index].isCompleted.toggle()
        if !wasCompleted && tasks[index].isCompleted {
            tasks[index].completedAt = Date()
            tasksCompleted += 1
            HapticPlayer.success()
            SoundPlayer.complete()
            evaluateAchievements()
        } else {
            tasks[index].completedAt = nil
            HapticPlayer.light()
            SoundPlayer.tap()
        }
    }

    func deleteTask(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        HapticPlayer.medium()
        SoundPlayer.delete()
    }

    func filteredTasks(filter: TaskFilter) -> [TaskItem] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let filtered: [TaskItem]
        switch filter {
        case .all:
            filtered = tasks.filter { !$0.isCompleted }
        case .today:
            filtered = tasks.filter {
                !$0.isCompleted && calendar.isDate($0.dueDate, inSameDayAs: today)
            }
        case .overdue:
            filtered = tasks.filter {
                !$0.isCompleted && calendar.startOfDay(for: $0.dueDate) < today
            }
        case .upcoming:
            filtered = tasks.filter {
                !$0.isCompleted && calendar.startOfDay(for: $0.dueDate) > today
            }
        case .completed:
            filtered = tasks.filter { $0.isCompleted }
        }
        return filtered.sorted { lhs, rhs in
            if lhs.isCompleted != rhs.isCompleted {
                return !lhs.isCompleted && rhs.isCompleted
            }
            if lhs.priority.sortOrder != rhs.priority.sortOrder {
                return lhs.priority.sortOrder < rhs.priority.sortOrder
            }
            return lhs.dueDate < rhs.dueDate
        }
    }

    // MARK: - Focus

    func recordFocusSession(durationSeconds: Int, kind: FocusSessionKind) {
        let record = FocusSessionRecord(durationSeconds: durationSeconds, kind: kind)
        focusSessions.insert(record, at: 0)
        if kind == .focus {
            focusSessionsCompleted += 1
            totalFocusSeconds += durationSeconds
            HapticPlayer.success()
            SoundPlayer.complete()
            evaluateAchievements()
        } else {
            HapticPlayer.light()
            SoundPlayer.tap()
        }
    }

    // MARK: - Habits

    func addHabit(
        title: String,
        icon: String,
        reminderEnabled: Bool = false,
        reminderHour: Int = 9,
        reminderMinute: Int = 0
    ) {
        if reminderEnabled {
            HabitReminderScheduler.requestAuthorizationIfNeeded()
        }
        let habit = HabitItem(
            title: title,
            icon: icon,
            reminderEnabled: reminderEnabled,
            reminderHour: reminderHour,
            reminderMinute: reminderMinute
        )
        habits.insert(habit, at: 0)
        HapticPlayer.medium()
        SoundPlayer.tap()
    }

    func updateHabitReminder(_ habit: HabitItem, enabled: Bool, hour: Int, minute: Int) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        if enabled {
            HabitReminderScheduler.requestAuthorizationIfNeeded()
        }
        habits[index].reminderEnabled = enabled
        habits[index].reminderHour = hour
        habits[index].reminderMinute = minute
        HapticPlayer.selection()
        SoundPlayer.tap()
    }

    func deleteHabit(_ habit: HabitItem) {
        habits.removeAll { $0.id == habit.id }
        HapticPlayer.medium()
        SoundPlayer.delete()
    }

    func toggleHabitCheckIn(_ habit: HabitItem, on date: Date = Date()) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        let key = HabitItem.dayKey(for: date)
        let wasChecked = habits[index].checkIns.contains(key)
        pushUndo(.habitToggle(habitID: habit.id, dayKey: key, wasChecked: wasChecked))

        if wasChecked {
            habits[index].checkIns.removeAll { $0 == key }
            habitCheckIns = max(0, habitCheckIns - 1)
            HapticPlayer.light()
            SoundPlayer.tap()
        } else {
            habits[index].checkIns.append(key)
            habitCheckIns += 1
            let streak = habits[index].currentStreak(frozenDays: frozenDayKeys)
            if streak > longestStreak {
                longestStreak = streak
            }
            HapticPlayer.success()
            SoundPlayer.complete()
            evaluateAchievements()
        }
    }

    @discardableResult
    func useStreakFreeze() -> Bool {
        guard canUseStreakFreeze else {
            HapticPlayer.error()
            SoundPlayer.error()
            return false
        }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return false }
        let key = HabitItem.dayKey(for: yesterday)
        frozenDayKeys.insert(key)
        streakFreezeWeekKey = HabitItem.weekKey()
        HapticPlayer.success()
        SoundPlayer.success()
        return true
    }

    // MARK: - Undo

    private func pushUndo(_ action: UndoAction) {
        undoStack.append(action)
        if undoStack.count > 20 {
            undoStack.removeFirst(undoStack.count - 20)
        }
    }

    @discardableResult
    func undoLastAction() -> Bool {
        guard let action = undoStack.popLast() else {
            undoToastMessage = "Nothing to undo"
            HapticPlayer.error()
            return false
        }
        switch action {
        case let .taskToggle(taskID, wasCompleted, previousCompletedAt):
            guard let index = tasks.firstIndex(where: { $0.id == taskID }) else { return false }
            let currentlyCompleted = tasks[index].isCompleted
            tasks[index].isCompleted = wasCompleted
            tasks[index].completedAt = previousCompletedAt
            if !wasCompleted && currentlyCompleted {
                tasksCompleted = max(0, tasksCompleted - 1)
            } else if wasCompleted && !currentlyCompleted {
                tasksCompleted += 1
            }
            undoToastMessage = "Task undone"
        case let .habitToggle(habitID, dayKey, wasChecked):
            guard let index = habits.firstIndex(where: { $0.id == habitID }) else { return false }
            let currentlyChecked = habits[index].checkIns.contains(dayKey)
            if wasChecked && !currentlyChecked {
                habits[index].checkIns.append(dayKey)
                habitCheckIns += 1
            } else if !wasChecked && currentlyChecked {
                habits[index].checkIns.removeAll { $0 == dayKey }
                habitCheckIns = max(0, habitCheckIns - 1)
            }
            undoToastMessage = "Habit check-in undone"
        }
        HapticPlayer.medium()
        SoundPlayer.tap()
        return true
    }

    func clearUndoToast() {
        undoToastMessage = nil
    }

    func markWeeklyReviewSeen() {
        lastWeeklyReviewWeek = HabitItem.weekKey()
    }

    // MARK: - Weekly stats

    struct WeeklyReviewData {
        var focusMinutes: Int
        var focusSessions: Int
        var tasksDone: Int
        var habitCheckIns: Int
        var topCategory: String
        var bestStreak: Int
    }

    func weeklyReviewData() -> WeeklyReviewData {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday + 5) % 7
        let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) ?? today

        let weekSessions = focusSessions.filter {
            $0.kind == .focus && $0.startedAt >= monday
        }
        let focusMinutes = weekSessions.reduce(0) { $0 + $1.durationSeconds } / 60
        let tasksDone = tasks.filter {
            guard let completedAt = $0.completedAt else { return false }
            return completedAt >= monday
        }.count

        var checkIns = 0
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: monday) else { continue }
            let key = HabitItem.dayKey(for: day)
            checkIns += habits.reduce(0) { $0 + ($1.checkIns.contains(key) ? 1 : 0) }
        }

        var categoryCounts: [String: Int] = [:]
        for task in tasks where task.isCompleted {
            if let completedAt = task.completedAt, completedAt >= monday {
                categoryCounts[task.category, default: 0] += 1
            }
        }
        let top = categoryCounts.max(by: { $0.value < $1.value })?.key ?? "—"

        let best = habits.map { $0.currentStreak(frozenDays: frozenDayKeys) }.max() ?? longestStreak

        return WeeklyReviewData(
            focusMinutes: focusMinutes,
            focusSessions: weekSessions.count,
            tasksDone: tasksDone,
            habitCheckIns: checkIns,
            topCategory: top,
            bestStreak: best
        )
    }

    func categoryBreakdown(days: Int) -> [(category: String, count: Int)] {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: Date())) ?? Date()
        var counts: [String: Int] = [:]
        for task in tasks where task.isCompleted {
            if let completedAt = task.completedAt, completedAt >= start {
                counts[task.category, default: 0] += 1
            } else if task.completedAt == nil && task.isCompleted {
                counts[task.category, default: 0] += 1
            }
        }
        return counts
            .map { (category: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    // MARK: - Achievements

    func isUnlocked(_ achievement: AchievementDefinition) -> Bool {
        unlockedAchievementIDs.contains(achievement.id)
    }

    func evaluateAchievements() {
        let snapshot = statsSnapshot
        for achievement in AchievementDefinition.all {
            if !unlockedAchievementIDs.contains(achievement.id), achievement.requirement(snapshot) {
                unlockedAchievementIDs.insert(achievement.id)
                enqueueBanner(
                    AchievementBannerItem(
                        id: achievement.id,
                        title: achievement.title,
                        subtitle: achievement.subtitle
                    )
                )
            }
        }
    }

    func enqueueBanner(_ item: AchievementBannerItem) {
        bannerQueue.append(item)
        if currentBanner == nil {
            presentNextBanner()
        }
    }

    func dismissCurrentBanner() {
        currentBanner = nil
        presentNextBanner()
    }

    private func presentNextBanner() {
        guard currentBanner == nil, !bannerQueue.isEmpty else { return }
        currentBanner = bannerQueue.removeFirst()
    }

    // MARK: - Reset

    func resetAllData() {
        let domain = Bundle.main.bundleIdentifier
        if let domain {
            defaults.removePersistentDomain(forName: domain)
        }
        defaults.synchronize()
        HabitReminderScheduler.cancelAll()

        hasSeenOnboarding = false
        tasks = []
        habits = []
        focusSessions = []
        unlockedAchievementIDs = []
        focusMode = .classic
        focusDurationSeconds = 1500
        breakDurationSeconds = 300
        dailyFocusGoalMinutes = 60
        tasksCompleted = 0
        focusSessionsCompleted = 0
        habitCheckIns = 0
        totalFocusSeconds = 0
        longestStreak = 0
        soundEnabled = true
        hapticsEnabled = true
        frozenDayKeys = []
        streakFreezeWeekKey = ""
        lastWeeklyReviewWeek = ""
        undoStack = []
        undoToastMessage = nil
        bannerQueue = []
        currentBanner = nil

        NotificationCenter.default.post(name: .dataReset, object: nil)
        HapticPlayer.heavy()
        SoundPlayer.delete()
    }

    // MARK: - Persistence

    private func persist<T: Encodable>(_ value: T, key: String) {
        if let data = try? encoder.encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(type, from: data)
    }
}
