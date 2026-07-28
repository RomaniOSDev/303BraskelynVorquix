import SwiftUI

struct ContentView: View {
    @StateObject private var store = AppDataStore.shared
    @State private var showWeeklyReview = false

    var body: some View {
        Group {
            if store.hasSeenOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .environmentObject(store)
        .achievementBanner(store: store)
        .preferredColorScheme(.dark)
        .overlay(alignment: .top) {
            if let message = store.undoToastMessage {
                Text(message)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color("AppBackground"))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color("AppPrimary"))
                    .clipShape(Capsule())
                    .padding(.top, 56)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                            withAnimation {
                                store.clearUndoToast()
                            }
                        }
                    }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: store.undoToastMessage)
        .onReceive(NotificationCenter.default.publisher(for: .deviceDidShake)) { _ in
            _ = store.undoLastAction()
        }
        .onAppear {
            if store.hasSeenOnboarding && store.shouldShowWeeklyReview {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    showWeeklyReview = true
                }
            }
        }
        .sheet(isPresented: $showWeeklyReview) {
            WeeklyReviewView()
        }
    }
}
