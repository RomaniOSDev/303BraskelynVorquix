import SwiftUI

enum FocusHabitsSegment: String, CaseIterable, Identifiable {
    case focus = "Focus"
    case habits = "Habits"

    var id: String { rawValue }
}

struct FocusHabitsContainerView: View {
    @State private var segment: FocusHabitsSegment = .focus

    var body: some View {
        VStack(spacing: 0) {
            Picker("Section", selection: $segment) {
                ForEach(FocusHabitsSegment.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .onChange(of: segment) { _ in
                HapticPlayer.selection()
                SoundPlayer.tap()
            }

            Group {
                switch segment {
                case .focus:
                    FocusTimerView()
                case .habits:
                    HabitsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct FocusTimerView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.scenePhase) private var scenePhase

    @State private var isRunning = false
    @State private var isFocusMode = true
    @State private var remainingSeconds = 1500
    @State private var endDate: Date?
    @State private var pausedRemaining: Int?
    @State private var showSuccess = false
    @State private var lastTickSecond: Int = -1

    private let focusPresets = [15, 25, 45]
    private let breakPresets = [3, 5, 10]

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 16) {
                    bannerHeader
                    modePicker
                    dailyGoalCard
                    if !isRunning {
                        durationPresets
                    }
                    timerCard
                    controlButtons
                    historySection
                }
                .padding(.bottom, 24)
            }

            SuccessCheckmarkOverlay(isShowing: $showSuccess)
        }
        .dismissKeyboardOnTap()
        .onAppear {
            if !isRunning {
                remainingSeconds = isFocusMode ? store.focusDurationSeconds : store.breakDurationSeconds
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase == .inactive || phase == .background {
                pauseTimer()
            }
        }
        .onChange(of: store.focusDurationSeconds) { _ in
            if !isRunning && isFocusMode {
                remainingSeconds = store.focusDurationSeconds
            }
        }
        .onChange(of: store.breakDurationSeconds) { _ in
            if !isRunning && !isFocusMode {
                remainingSeconds = store.breakDurationSeconds
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .dataReset)) { _ in
            isRunning = false
            endDate = nil
            pausedRemaining = nil
            isFocusMode = true
            remainingSeconds = store.focusDurationSeconds
        }
    }

    private var bannerHeader: some View {
        ZStack(alignment: .bottomLeading) {
            Image("banner_focus")
                .resizable()
                .scaledToFill()
                .frame(height: 110)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [Color("AppBackground").opacity(0.15), Color("AppBackground").opacity(0.9)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(isFocusMode ? "Focus Session" : "Break Time")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(isFocusMode ? store.focusMode.rawValue : "Recover and reset")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 14)
        }
        .frame(height: 110)
    }

    private var modePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(FocusModePreset.allCases) { mode in
                    Button {
                        guard !isRunning else { return }
                        pausedRemaining = nil
                        store.applyFocusMode(mode)
                        isFocusMode = true
                        remainingSeconds = store.focusDurationSeconds
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(mode.rawValue)
                                .font(.system(size: 13, weight: .bold))
                            Text(mode.subtitle)
                                .font(.system(size: 10, weight: .medium))
                        }
                        .foregroundStyle(store.focusMode == mode ? Color("AppBackground") : Color("AppTextSecondary"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(store.focusMode == mode ? Color("AppPrimary") : Color("AppSurface"))
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(isRunning)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var dailyGoalCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(Color("AppBackground").opacity(0.55), lineWidth: 8)
                    .frame(width: 56, height: 56)
                Circle()
                    .trim(from: 0, to: store.dailyGoalProgress)
                    .stroke(Color("AppPrimary"), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(-90))
                Text("\(Int(store.dailyGoalProgress * 100))%")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Daily Focus Goal")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text("\(store.todayFocusMinutes) / \(store.dailyFocusGoalMinutes) min today")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("AppSurface"))
        )
        .padding(.horizontal, 16)
    }

    private var durationPresets: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isFocusMode ? "Focus length" : "Break length")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color("AppTextSecondary"))
                .padding(.horizontal, 16)

            HStack(spacing: 8) {
                ForEach(isFocusMode ? focusPresets : breakPresets, id: \.self) { minutes in
                    let selected = (isFocusMode ? store.focusDurationSeconds : store.breakDurationSeconds) == minutes * 60
                    Button {
                        pausedRemaining = nil
                        if isFocusMode {
                            store.setFocusDurationMinutes(minutes)
                        } else {
                            store.setBreakDurationMinutes(minutes)
                        }
                        remainingSeconds = minutes * 60
                    } label: {
                        Text("\(minutes)m")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(selected ? Color("AppBackground") : Color("AppTextSecondary"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(selected ? Color("AppAccent") : Color("AppSurface"))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var timerCard: some View {
        VStack(spacing: 18) {
            TimelineView(.animation(minimumInterval: 0.25, paused: !isRunning)) { context in
                let display = currentRemaining(at: context.date)
                ZStack {
                    Circle()
                        .stroke(Color("AppSurface"), lineWidth: 14)
                        .frame(width: 200, height: 200)

                    Circle()
                        .trim(from: 0, to: progress(for: display))
                        .stroke(
                            AngularGradient(
                                colors: [Color("AppPrimary"), Color("AppAccent"), Color("AppPrimary")],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 14, lineCap: .round)
                        )
                        .frame(width: 200, height: 200)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.2), value: display)

                    Text(formatTime(display))
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .monospacedDigit()
                }
                .onChange(of: display) { value in
                    if isRunning && value <= 0 {
                        completeSession()
                    }
                    handleTick(remaining: value)
                }
            }
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color("AppPrimary").opacity(0.2), radius: 16, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private var controlButtons: some View {
        HStack(spacing: 12) {
            if isRunning {
                Button {
                    pauseTimer()
                    HapticPlayer.medium()
                    SoundPlayer.tap()
                } label: {
                    Label("Pause", systemImage: "pause.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color("AppSurface"))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    resetTimer()
                    HapticPlayer.light()
                    SoundPlayer.tap()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color("AppTextSecondary"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color("AppSurface").opacity(0.7))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    startTimer()
                } label: {
                    Label(isFocusMode ? "Start Focus" : "Start Break", systemImage: "play.fill")
                        .font(.system(size: 16, weight: .bold))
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
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: Color("AppPrimary").opacity(0.4), radius: 10, y: 4)
                }
                .buttonStyle(.plain)

                if remainingSeconds != (isFocusMode ? store.focusDurationSeconds : store.breakDurationSeconds) {
                    Button {
                        resetTimer()
                        HapticPlayer.light()
                        SoundPlayer.tap()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color("AppTextSecondary"))
                            .frame(width: 52, height: 52)
                            .background(Color("AppSurface"))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Session History")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color("AppTextPrimary"))
                .padding(.horizontal, 16)

            if store.focusSessions.isEmpty {
                Text("No sessions yet — start your first focus block.")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color("AppTextSecondary"))
                    .padding(.horizontal, 16)
            } else {
                ForEach(store.focusSessions.prefix(8)) { session in
                    HStack {
                        Image(systemName: session.kind == .focus ? "bolt.fill" : "cup.and.saucer.fill")
                            .foregroundStyle(Color("AppPrimary"))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.kind == .focus ? "Focus" : "Break")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color("AppTextPrimary"))
                            Text(session.startedAt, style: .date)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        Spacer()
                        Text("\(session.durationSeconds / 60) min")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Color("AppAccent"))
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color("AppSurface"))
                    )
                    .padding(.horizontal, 16)
                }
            }
        }
    }

    private func currentRemaining(at date: Date) -> Int {
        if isRunning, let endDate {
            return max(0, Int(ceil(endDate.timeIntervalSince(date))))
        }
        if let pausedRemaining {
            return pausedRemaining
        }
        return isFocusMode ? store.focusDurationSeconds : store.breakDurationSeconds
    }

    private func progress(for remaining: Int) -> CGFloat {
        let total = CGFloat(isFocusMode ? store.focusDurationSeconds : store.breakDurationSeconds)
        guard total > 0 else { return 0 }
        return CGFloat(remaining) / total
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func handleTick(remaining: Int) {
        guard isRunning, isFocusMode, store.focusMode.hasTickSound else { return }
        guard remaining != lastTickSecond else { return }
        lastTickSecond = remaining
        SoundPlayer.tick()
    }

    private func startTimer() {
        HapticPlayer.medium()
        SoundPlayer.tap()
        // Prefer explicit pause resume; otherwise always use store duration (selected preset).
        let base = pausedRemaining
            ?? (isFocusMode ? store.focusDurationSeconds : store.breakDurationSeconds)
        remainingSeconds = base
        endDate = Date().addingTimeInterval(TimeInterval(base))
        pausedRemaining = nil
        lastTickSecond = -1
        isRunning = true
    }

    private func pauseTimer() {
        guard isRunning else { return }
        if let endDate {
            remainingSeconds = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
        }
        pausedRemaining = remainingSeconds
        isRunning = false
        self.endDate = nil
    }

    private func resetTimer() {
        isRunning = false
        endDate = nil
        pausedRemaining = nil
        lastTickSecond = -1
        remainingSeconds = isFocusMode ? store.focusDurationSeconds : store.breakDurationSeconds
    }

    private func completeSession() {
        guard isRunning else { return }
        isRunning = false
        endDate = nil
        pausedRemaining = nil
        lastTickSecond = -1
        let duration = isFocusMode ? store.focusDurationSeconds : store.breakDurationSeconds
        store.recordFocusSession(durationSeconds: duration, kind: isFocusMode ? .focus : .breakTime)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showSuccess = true
        }
        isFocusMode.toggle()
        remainingSeconds = isFocusMode ? store.focusDurationSeconds : store.breakDurationSeconds
    }
}
