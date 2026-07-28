import SwiftUI

struct WeeklyReviewView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    private var data: AppDataStore.WeeklyReviewData {
        store.weeklyReviewData()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(Color("AppPrimary"))
                        Text("Weekly Review")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text(motivationalLine)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color("AppTextSecondary"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12)
                    }
                    .padding(.top, 8)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        metric(title: "Focus", value: "\(data.focusMinutes)m", icon: "timer")
                        metric(title: "Sessions", value: "\(data.focusSessions)", icon: "bolt.fill")
                        metric(title: "Tasks", value: "\(data.tasksDone)", icon: "checkmark.circle.fill")
                        metric(title: "Check-ins", value: "\(data.habitCheckIns)", icon: "leaf.fill")
                        metric(title: "Top category", value: data.topCategory, icon: "folder.fill")
                        metric(title: "Best streak", value: "\(data.bestStreak)d", icon: "flame.fill")
                    }
                }
                .padding(16)
            }
            .background(Color("AppBackground"))
            .navigationTitle("This Week")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        store.markWeeklyReviewSeen()
                        HapticPlayer.success()
                        SoundPlayer.success()
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var motivationalLine: String {
        if data.focusMinutes >= 120 {
            return "Outstanding focus week — you put in serious deep work."
        }
        if data.tasksDone >= 10 {
            return "You cleared a lot of tasks. Keep that momentum going."
        }
        if data.habitCheckIns >= 14 {
            return "Habits are sticking. Consistency beats intensity."
        }
        if data.focusMinutes == 0 && data.tasksDone == 0 {
            return "A quiet week — next week is a fresh start. One session is enough."
        }
        return "Solid progress. Small wins compound into big results."
    }

    private func metric(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color("AppPrimary"))
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color("AppTextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color("AppSurface"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.15), lineWidth: 1)
        )
    }
}
