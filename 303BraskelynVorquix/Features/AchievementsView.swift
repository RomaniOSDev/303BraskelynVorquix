import SwiftUI

struct AchievementsView: View {
    @EnvironmentObject private var store: AppDataStore

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                metricsCard
                Text("Achievements")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .padding(.horizontal, 16)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(AchievementDefinition.all) { achievement in
                        AchievementCell(
                            achievement: achievement,
                            unlocked: store.isUnlocked(achievement)
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Achievements")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(Color("AppTextPrimary"))
            Text("Unlock milestones as you grow")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private var metricsCard: some View {
        let unlockedCount = store.unlockedAchievementIDs.count
        return HStack(spacing: 0) {
            metricItem(title: "Unlocked", value: "\(unlockedCount)/8")
            Divider().frame(height: 36).overlay(Color("AppPrimary").opacity(0.25))
            metricItem(title: "Tasks", value: "\(store.tasksCompleted)")
            Divider().frame(height: 36).overlay(Color("AppPrimary").opacity(0.25))
            metricItem(title: "Focus", value: "\(store.totalFocusMinutes)m")
            Divider().frame(height: 36).overlay(Color("AppPrimary").opacity(0.25))
            metricItem(title: "Streak", value: "\(store.longestStreak)d")
        }
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color("AppSurface"), Color("AppSurface").opacity(0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color("AppPrimary").opacity(0.2), radius: 12, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.25), lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private func metricItem(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Color("AppPrimary"))
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity)
    }
}

struct AchievementCell: View {
    let achievement: AchievementDefinition
    let unlocked: Bool

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        unlocked
                            ? LinearGradient(
                                colors: [Color("AppPrimary"), Color("AppAccent")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [Color("AppBackground"), Color("AppBackground")],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                    )
                    .frame(width: 52, height: 52)
                Image(systemName: achievement.icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(unlocked ? Color("AppBackground") : Color("AppTextSecondary"))
            }

            Text(achievement.title)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(unlocked ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(minHeight: 32)

            Text(achievement.subtitle)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(minHeight: 28)

            Text(unlocked ? "Unlocked" : "Locked")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(unlocked ? Color("AppPrimary") : Color("AppTextSecondary"))
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: unlocked ? Color("AppPrimary").opacity(0.25) : Color.clear, radius: 8, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(unlocked ? Color("AppPrimary").opacity(0.45) : Color("AppTextSecondary").opacity(0.15), lineWidth: 1)
        )
        .opacity(unlocked ? 1 : 0.72)
    }
}
