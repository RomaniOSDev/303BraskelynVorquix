import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var page = 0
    @State private var appearScale: CGFloat = 0.6
    @State private var appearOpacity: Double = 0

    private let pages: [(title: String, subtitle: String, illustration: OnboardingIllustration)] = [
        (
            "Manage Your Tasks",
            "Easily allocate your tasks for efficient tracking and management.",
            .tasks
        ),
        (
            "Optimize Focus",
            "Engage the focus optimizer to enhance your attention during work sessions.",
            .focus
        ),
        (
            "Track Your Habits",
            "Start by logging your first habit to build insightful routines.",
            .habits
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 24)

            OnboardingArtView(kind: pages[page].illustration)
                .frame(height: 220)
                .scaleEffect(appearScale)
                .opacity(appearOpacity)
                .padding(.horizontal, 24)

            Spacer(minLength: 20)

            Text(pages[page].title)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            Text(pages[page].subtitle)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
                .padding(.top, 12)

            Spacer(minLength: 28)

            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? Color("AppPrimary") : Color("AppTextSecondary").opacity(0.35))
                        .frame(width: index == page ? 22 : 8, height: 8)
                        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: page)
                }
            }
            .padding(.bottom, 28)

            Button {
                HapticPlayer.medium()
                SoundPlayer.tap()
                if page < pages.count - 1 {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                        page += 1
                    }
                    animateIllustration()
                } else {
                    store.completeOnboarding()
                }
            } label: {
                Text(page < pages.count - 1 ? "Next" : "Get Started")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color("AppBackground"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color("AppPrimary").opacity(0.4), radius: 10, y: 4)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 40)
        }
        .screenBackground()
        .onAppear {
            animateIllustration()
        }
    }

    private func animateIllustration() {
        appearScale = 0.6
        appearOpacity = 0
        withAnimation(.spring(response: 0.55, dampingFraction: 0.7)) {
            appearScale = 1
            appearOpacity = 1
        }
    }
}

enum OnboardingIllustration {
    case tasks
    case focus
    case habits
}

struct OnboardingArtView: View {
    let kind: OnboardingIllustration

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color("AppPrimary").opacity(0.35), Color.clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 140
                    )
                )
                .frame(width: 260, height: 260)

            switch kind {
            case .tasks:
                TasksIllustration()
            case .focus:
                FocusIllustration()
            case .habits:
                HabitsIllustration()
            }
        }
    }
}

private struct TasksIllustration: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("AppSurface"))
                .frame(width: 160, height: 180)
                .shadow(color: Color("AppPrimary").opacity(0.3), radius: 16, y: 8)

            VStack(alignment: .leading, spacing: 14) {
                ForEach(0..<3, id: \.self) { index in
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Color("AppPrimary"), lineWidth: 2)
                            .frame(width: 18, height: 18)
                            .overlay {
                                if index == 0 {
                                    Path { path in
                                        path.move(to: CGPoint(x: 4, y: 9))
                                        path.addLine(to: CGPoint(x: 8, y: 13))
                                        path.addLine(to: CGPoint(x: 14, y: 5))
                                    }
                                    .stroke(Color("AppPrimary"), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                                }
                            }
                        Capsule()
                            .fill(index == 0 ? Color("AppPrimary").opacity(0.7) : Color("AppTextSecondary").opacity(0.35))
                            .frame(height: 10)
                    }
                }
            }
            .padding(24)
            .frame(width: 160)
        }
    }
}

private struct FocusIllustration: View {
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color("AppSurface"), lineWidth: 18)
                .frame(width: 150, height: 150)
            Circle()
                .trim(from: 0, to: 0.72)
                .stroke(
                    AngularGradient(
                        colors: [Color("AppPrimary"), Color("AppAccent"), Color("AppPrimary")],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .frame(width: 150, height: 150)
                .rotationEffect(.degrees(-90))

            Path { path in
                path.move(to: CGPoint(x: 75, y: 75))
                path.addLine(to: CGPoint(x: 75, y: 35))
            }
            .stroke(Color("AppPrimary"), style: StrokeStyle(lineWidth: 4, lineCap: .round))
            .frame(width: 150, height: 150)

            Circle()
                .fill(Color("AppPrimary"))
                .frame(width: 12, height: 12)
        }
    }
}

private struct HabitsIllustration: View {
    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<5, id: \.self) { index in
                VStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(index < 3 ? Color("AppPrimary") : Color("AppSurface"))
                        .frame(width: 36, height: 36)
                        .overlay {
                            if index < 3 {
                                Path { path in
                                    path.move(to: CGPoint(x: 10, y: 18))
                                    path.addLine(to: CGPoint(x: 16, y: 24))
                                    path.addLine(to: CGPoint(x: 26, y: 12))
                                }
                                .stroke(Color("AppBackground"), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                            }
                        }
                        .shadow(color: index < 3 ? Color("AppPrimary").opacity(0.4) : .clear, radius: 6, y: 2)
                }
            }
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color("AppPrimary").opacity(0.25), radius: 14, y: 6)
        )
    }
}
