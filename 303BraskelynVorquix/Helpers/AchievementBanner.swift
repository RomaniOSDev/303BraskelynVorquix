import SwiftUI

struct AchievementBannerView: View {
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color("AppBackground"))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Achievement Unlocked")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color("AppTextSecondary"))
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color("AppTextSecondary"))
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color("AppPrimary").opacity(0.35), radius: 12, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.8), Color("AppAccent").opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .padding(.horizontal, 20)
    }
}

struct AchievementBannerOverlay: ViewModifier {
    @ObservedObject var store: AppDataStore

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let banner = store.currentBanner {
                    AchievementBannerView(title: banner.title, subtitle: banner.subtitle)
                        .padding(.top, 12)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(100)
                        .onAppear {
                            HapticPlayer.success()
                            SoundPlayer.success()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                                store.dismissCurrentBanner()
                            }
                        }
                }
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: store.currentBanner?.id)
    }
}

extension View {
    func achievementBanner(store: AppDataStore) -> some View {
        modifier(AchievementBannerOverlay(store: store))
    }
}

struct SuccessCheckmarkOverlay: View {
    @Binding var isShowing: Bool

    var body: some View {
        if isShowing {
            ZStack {
                Circle()
                    .fill(Color("AppPrimary").opacity(0.2))
                    .frame(width: 88, height: 88)
                    .scaleEffect(isShowing ? 1.15 : 0.6)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(Color("AppPrimary"))
                    .scaleEffect(isShowing ? 1 : 0.4)
                    .opacity(isShowing ? 1 : 0)
            }
            .allowsHitTesting(false)
            .transition(.scale.combined(with: .opacity))
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                    withAnimation(.easeOut(duration: 0.25)) {
                        isShowing = false
                    }
                }
            }
        }
    }
}
