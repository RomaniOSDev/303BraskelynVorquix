import SwiftUI
import Charts

struct DayStatPoint: Identifiable {
    let id: Date
    let date: Date
    let label: String
    let value: Double
}

struct StatisticsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var rangeDays = 7
    @State private var showWeeklyReview = false

    private let calendar = Calendar.current

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                weeklyReviewButton
                rangePicker
                summaryGrid
                focusChartCard
                habitsChartCard
                tasksChartCard
                categoryChartCard
                achievementsSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .dismissKeyboardOnTap()
        .sheet(isPresented: $showWeeklyReview) {
            WeeklyReviewView()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Statistics")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(Color("AppTextPrimary"))
            Text("Focus, habits & tasks over time")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
    }

    private var weeklyReviewButton: some View {
        Button {
            HapticPlayer.medium()
            SoundPlayer.tap()
            showWeeklyReview = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color("AppBackground"))
                    .frame(width: 36, height: 36)
                    .background(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly Review")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text("See how this week went")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color("AppSurface"))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color("AppPrimary").opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var rangePicker: some View {
        HStack(spacing: 8) {
            ForEach([7, 14, 30], id: \.self) { days in
                Button {
                    HapticPlayer.selection()
                    SoundPlayer.tap()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        rangeDays = days
                    }
                } label: {
                    Text("\(days)d")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(rangeDays == days ? Color("AppBackground") : Color("AppTextSecondary"))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background {
                            Capsule()
                                .fill(rangeDays == days ? Color("AppPrimary") : Color("AppSurface"))
                        }
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }

    private var summaryGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            summaryTile(title: "Focus min", value: "\(Int(focusPoints.map(\.value).reduce(0, +)))", icon: "timer")
            summaryTile(title: "Sessions", value: "\(focusSessionCount)", icon: "bolt.fill")
            summaryTile(title: "Check-ins", value: "\(Int(habitPoints.map(\.value).reduce(0, +)))", icon: "leaf.fill")
            summaryTile(title: "Tasks done", value: "\(Int(taskPoints.map(\.value).reduce(0, +)))", icon: "checkmark.circle.fill")
        }
    }

    private func summaryTile(title: String, value: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color("AppPrimary"))
                .frame(width: 28, height: 28)
                .background(Color("AppPrimary").opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color("AppSurface"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.15), lineWidth: 1)
        )
    }

    private var focusChartCard: some View {
        chartCard(title: "Focus minutes", subtitle: "Completed focus sessions") {
            Chart(focusPoints) { point in
                BarMark(
                    x: .value("Day", point.label),
                    y: .value("Minutes", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color("AppPrimary"), Color("AppAccent")],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
                .cornerRadius(4)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color("AppPrimary").opacity(0.2))
                    AxisValueLabel()
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .frame(height: 180)
        }
    }

    private var habitsChartCard: some View {
        chartCard(title: "Habit check-ins", subtitle: "Daily completions") {
            Chart(habitPoints) { point in
                AreaMark(
                    x: .value("Day", point.label),
                    y: .value("Check-ins", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.45), Color("AppPrimary").opacity(0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value("Day", point.label),
                    y: .value("Check-ins", point.value)
                )
                .foregroundStyle(Color("AppPrimary"))
                .lineStyle(StrokeStyle(lineWidth: 2.5))
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Day", point.label),
                    y: .value("Check-ins", point.value)
                )
                .foregroundStyle(Color("AppAccent"))
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color("AppPrimary").opacity(0.2))
                    AxisValueLabel()
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .frame(height: 180)
        }
    }

    private var tasksChartCard: some View {
        chartCard(title: "Tasks completed", subtitle: "By completion day") {
            Chart(taskPoints) { point in
                BarMark(
                    x: .value("Day", point.label),
                    y: .value("Tasks", point.value)
                )
                .foregroundStyle(Color("AppAccent").opacity(0.85))
                .cornerRadius(4)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color("AppPrimary").opacity(0.2))
                    AxisValueLabel()
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .frame(height: 180)
        }
    }

    private var categoryChartCard: some View {
        let breakdown = store.categoryBreakdown(days: rangeDays)
        return chartCard(title: "Categories", subtitle: "Completed tasks by category") {
            if breakdown.isEmpty {
                Text("Complete tasks to see category breakdown.")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color("AppTextSecondary"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 24)
            } else {
                Chart(breakdown, id: \.category) { item in
                    BarMark(
                        x: .value("Count", item.count),
                        y: .value("Category", item.category)
                    )
                    .foregroundStyle(Color("AppPrimary"))
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color("AppPrimary").opacity(0.2))
                        AxisValueLabel()
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                .frame(height: CGFloat(max(140, breakdown.count * 36)))
            }
        }
    }

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Achievements")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Spacer()
                Text("\(store.unlockedAchievementIDs.count)/8")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color("AppPrimary"))
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(AchievementDefinition.all) { achievement in
                    AchievementCell(
                        achievement: achievement,
                        unlocked: store.isUnlocked(achievement)
                    )
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("AppSurface"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.15), lineWidth: 1)
        )
    }

    private func chartCard<Content: View>(title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            content()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color("AppPrimary").opacity(0.12), radius: 10, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.15), lineWidth: 1)
        )
    }

    private var dayStarts: [Date] {
        let today = calendar.startOfDay(for: Date())
        return (0..<rangeDays).compactMap { offset in
            calendar.date(byAdding: .day, value: -(rangeDays - 1 - offset), to: today)
        }
    }

    private var focusPoints: [DayStatPoint] {
        dayStarts.map { day in
            let minutes = store.focusSessions
                .filter { $0.kind == .focus && calendar.isDate($0.startedAt, inSameDayAs: day) }
                .reduce(0) { $0 + $1.durationSeconds } / 60
            return DayStatPoint(id: day, date: day, label: shortLabel(day), value: Double(minutes))
        }
    }

    private var focusSessionCount: Int {
        store.focusSessions.filter { session in
            session.kind == .focus && dayStarts.contains { calendar.isDate(session.startedAt, inSameDayAs: $0) }
        }.count
    }

    private var habitPoints: [DayStatPoint] {
        dayStarts.map { day in
            let key = HabitItem.dayKey(for: day, calendar: calendar)
            let count = store.habits.reduce(0) { partial, habit in
                partial + (habit.checkIns.contains(key) ? 1 : 0)
            }
            return DayStatPoint(id: day, date: day, label: shortLabel(day), value: Double(count))
        }
    }

    private var taskPoints: [DayStatPoint] {
        dayStarts.map { day in
            let count = store.tasks.filter { task in
                guard task.isCompleted, let completedAt = task.completedAt else { return false }
                return calendar.isDate(completedAt, inSameDayAs: day)
            }.count
            return DayStatPoint(id: day, date: day, label: shortLabel(day), value: Double(count))
        }
    }

    private func shortLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = rangeDays > 14 ? "d" : "E"
        return formatter.string(from: date)
    }
}
