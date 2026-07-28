import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case tasks
    case focusHabits
    case statistics
    case settings

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .tasks: return "Tasks"
        case .focusHabits: return "Focus"
        case .statistics: return "Stats"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .tasks: return "checklist"
        case .focusHabits: return "timer"
        case .statistics: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var selectedTab: AppTab = .tasks

    var body: some View {
        Group {
            switch selectedTab {
            case .tasks:
                TasksView()
            case .focusHabits:
                FocusHabitsContainerView()
            case .statistics:
                StatisticsView()
            case .settings:
                SettingsView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .screenBackground()
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    HapticPlayer.selection()
                    SoundPlayer.tap()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 18, weight: .semibold))
                        Text(tab.title)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(selectedTab == tab ? Color("AppBackground") : Color("AppTextSecondary"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background {
                        if selectedTab == tab {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color("AppPrimary"), Color("AppAccent")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: Color("AppPrimary").opacity(0.35), radius: 8, y: 2)
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(
            Color("AppSurface")
                .overlay(
                    Rectangle()
                        .fill(Color("AppPrimary").opacity(0.15))
                        .frame(height: 1),
                    alignment: .top
                )
                .shadow(color: Color("AppBackground").opacity(0.6), radius: 12, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
