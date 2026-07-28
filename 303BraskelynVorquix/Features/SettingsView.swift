import SwiftUI
import StoreKit

struct SettingsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showResetAlert = false
    @State private var showWeeklyReview = false

    private let goalOptions = [30, 45, 60, 90, 120]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                dailyGoalGroup
                preferencesGroup
                settingsGroup
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .dismissKeyboardOnTap()
        .sheet(isPresented: $showWeeklyReview) {
            WeeklyReviewView()
        }
        .alert("Reset All Data?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                store.resetAllData()
            }
        } message: {
            Text("This clears all tasks, habits, sessions, and achievements. This cannot be undone.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Settings")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(Color("AppTextPrimary"))
            Text("Preferences & data")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
    }

    private var dailyGoalGroup: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Daily Focus Goal")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color("AppTextPrimary"))
            Text("Target focus minutes per day")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color("AppTextSecondary"))

            HStack(spacing: 8) {
                ForEach(goalOptions, id: \.self) { minutes in
                    Button {
                        store.dailyFocusGoalMinutes = minutes
                        HapticPlayer.selection()
                        SoundPlayer.tap()
                    } label: {
                        Text("\(minutes)m")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(
                                store.dailyFocusGoalMinutes == minutes
                                    ? Color("AppBackground")
                                    : Color("AppTextSecondary")
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(
                                        store.dailyFocusGoalMinutes == minutes
                                            ? Color("AppPrimary")
                                            : Color("AppBackground").opacity(0.45)
                                    )
                            )
                    }
                    .buttonStyle(.plain)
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
                .stroke(Color("AppPrimary").opacity(0.12), lineWidth: 1)
        )
    }

    private var preferencesGroup: some View {
        VStack(spacing: 0) {
            if SoundPlayer.hasSoundEffects {
                toggleRow(
                    title: "Sound Effects",
                    icon: "speaker.wave.2.fill",
                    tint: Color("AppPrimary"),
                    isOn: $store.soundEnabled
                )
                divider
            }
            toggleRow(
                title: "Haptic Feedback",
                icon: "hand.tap.fill",
                tint: Color("AppAccent"),
                isOn: $store.hapticsEnabled
            )
        }
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("AppSurface"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.12), lineWidth: 1)
        )
    }

    private var settingsGroup: some View {
        VStack(spacing: 0) {
            settingsRow(title: "Weekly Review", icon: "sparkles", tint: Color("AppPrimary")) {
                showWeeklyReview = true
            }
            divider
            settingsRow(title: "Rate Us", icon: "star.fill", tint: Color("AppPrimary")) {
                requestReview()
            }
            divider
            settingsRow(title: "Privacy Policy", icon: "hand.raised.fill", tint: Color("AppAccent")) {
                openURL(AppLinks.privacyPolicy)
            }
            divider
            settingsRow(title: "Terms of Use", icon: "doc.text.fill", tint: Color("AppAccent")) {
                openURL(AppLinks.termsOfUse)
            }
            divider
            settingsRow(title: "Reset All Data", icon: "trash.fill", tint: Color("AppAccent"), destructive: true) {
                HapticPlayer.heavy()
                showResetAlert = true
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("AppSurface"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.12), lineWidth: 1)
        )
    }

    private var divider: some View {
        Rectangle()
            .fill(Color("AppPrimary").opacity(0.1))
            .frame(height: 1)
            .padding(.leading, 52)
    }

    private func toggleRow(
        title: String,
        icon: String,
        tint: Color,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color("AppTextPrimary"))

            Spacer()

            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(Color("AppPrimary"))
                .onChange(of: isOn.wrappedValue) { _ in
                    HapticPlayer.selection()
                    if isOn.wrappedValue {
                        SoundPlayer.tap()
                    }
                }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    private func settingsRow(
        title: String,
        icon: String,
        tint: Color,
        destructive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            HapticPlayer.light()
            SoundPlayer.tap()
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(destructive ? Color("AppAccent") : tint)
                    .frame(width: 28, height: 28)
                    .background((destructive ? Color("AppAccent") : tint).opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(destructive ? Color("AppAccent") : Color("AppTextPrimary"))

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func openURL(_ string: String) {
        guard let url = URL(string: string) else { return }
        UIApplication.shared.open(url)
    }

    private func requestReview() {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive })
            ?? UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first
        else { return }
        SKStoreReviewController.requestReview(in: scene)
    }
}
