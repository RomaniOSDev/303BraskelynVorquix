import SwiftUI

struct HabitsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showAdd = false
    @State private var showSuccess = false
    @State private var freezeMessage: String?

    private let weekDays: [Date] = {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday + 5) % 7
        guard let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) else {
            return []
        }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: monday) }
    }()

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                header

                if store.habits.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            ForEach(store.habits) { habit in
                                HabitCardView(habit: habit, weekDays: weekDays)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 24)
                    }
                }
            }

            Button {
                HapticPlayer.medium()
                SoundPlayer.tap()
                showAdd = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color("AppBackground"))
                    .frame(width: 58, height: 58)
                    .background(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
                    .shadow(color: Color("AppPrimary").opacity(0.45), radius: 12, y: 4)
            }
            .padding(.trailing, 22)
            .padding(.bottom, 22)

            SuccessCheckmarkOverlay(isShowing: $showSuccess)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .allowsHitTesting(false)
        }
        .dismissKeyboardOnTap()
        .sheet(isPresented: $showAdd) {
            AddHabitSheet { title, icon, reminderEnabled, hour, minute in
                store.addHabit(
                    title: title,
                    icon: icon,
                    reminderEnabled: reminderEnabled,
                    reminderHour: hour,
                    reminderMinute: minute
                )
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    showSuccess = true
                }
            }
        }
        .alert("Streak Freeze", isPresented: Binding(
            get: { freezeMessage != nil },
            set: { if !$0 { freezeMessage = nil } }
        )) {
            Button("OK", role: .cancel) { freezeMessage = nil }
        } message: {
            Text(freezeMessage ?? "")
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Routine Builder")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text("Weekly check-ins & streaks")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Best")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color("AppTextSecondary"))
                    Text("\(store.longestStreak)d")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(Color("AppPrimary"))
                }
            }

            Button {
                if store.useStreakFreeze() {
                    freezeMessage = "Yesterday is frozen. Your streaks stay intact. (1 per week)"
                } else {
                    freezeMessage = "Freeze already used this week. Come back next week."
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "snowflake")
                        .font(.system(size: 13, weight: .bold))
                    Text(store.canUseStreakFreeze ? "Use Streak Freeze" : "Freeze Used This Week")
                        .font(.system(size: 13, weight: .semibold))
                    Spacer()
                }
                .foregroundStyle(store.canUseStreakFreeze ? Color("AppPrimary") : Color("AppTextSecondary"))
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color("AppSurface"))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color("AppPrimary").opacity(0.2), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "leaf.fill")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(Color("AppPrimary"))
            Text("No habits yet")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color("AppTextPrimary"))
            Text("Add a habit to start your routine")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color("AppTextSecondary"))
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

struct HabitCardView: View {
    @EnvironmentObject private var store: AppDataStore
    let habit: HabitItem
    let weekDays: [Date]
    @State private var showReminder = false

    private let dayLabels = ["M", "T", "W", "T", "F", "S", "S"]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: habit.icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color("AppBackground"))
                    .frame(width: 34, height: 34)
                    .background(Color("AppPrimary"))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text("Streak \(habit.currentStreak(frozenDays: store.frozenDayKeys)) days")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color("AppTextSecondary"))
                }

                Spacer()

                Button {
                    showReminder = true
                } label: {
                    Image(systemName: habit.reminderEnabled ? "bell.fill" : "bell")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(habit.reminderEnabled ? Color("AppPrimary") : Color("AppTextSecondary"))
                }
                .buttonStyle(.plain)

                Button {
                    store.deleteHabit(habit)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 6) {
                ForEach(Array(weekDays.enumerated()), id: \.offset) { index, day in
                    let checked = habit.isChecked(on: day)
                    let frozen = store.frozenDayKeys.contains(HabitItem.dayKey(for: day))
                    let isFuture = day > Calendar.current.startOfDay(for: Date())
                    Button {
                        guard !isFuture else { return }
                        store.toggleHabitCheckIn(habit, on: day)
                    } label: {
                        VStack(spacing: 6) {
                            Text(dayLabels[index])
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Color("AppTextSecondary"))
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(checked ? Color("AppPrimary") : (frozen ? Color("AppAccent").opacity(0.35) : Color("AppBackground").opacity(0.55)))
                                .frame(height: 36)
                                .overlay {
                                    if checked {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundStyle(Color("AppBackground"))
                                    } else if frozen {
                                        Image(systemName: "snowflake")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(Color("AppAccent"))
                                    }
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(Color("AppPrimary").opacity(isFuture ? 0.15 : 0.35), lineWidth: 1)
                                )
                                .opacity(isFuture ? 0.4 : 1)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .disabled(isFuture)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color("AppBackground").opacity(0.4), radius: 8, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.12), lineWidth: 1)
        )
        .sheet(isPresented: $showReminder) {
            HabitReminderSheet(habit: habit)
        }
    }
}

struct HabitReminderSheet: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    let habit: HabitItem
    @State private var enabled: Bool
    @State private var time: Date

    init(habit: HabitItem) {
        self.habit = habit
        _enabled = State(initialValue: habit.reminderEnabled)
        var comps = DateComponents()
        comps.hour = habit.reminderHour
        comps.minute = habit.reminderMinute
        _time = State(initialValue: Calendar.current.date(from: comps) ?? Date())
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Daily reminder", isOn: $enabled)
                    if enabled {
                        DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    Text("You'll get a local notification at this time each day.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .navigationTitle("Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let comps = Calendar.current.dateComponents([.hour, .minute], from: time)
                        store.updateHabitReminder(
                            habit,
                            enabled: enabled,
                            hour: comps.hour ?? 9,
                            minute: comps.minute ?? 0
                        )
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct AddHabitSheet: View {
    @Environment(\.dismiss) private var dismiss
    @FocusState private var titleFocused: Bool
    @State private var title = ""
    @State private var icon = "star.fill"
    @State private var shakeTrigger = 0
    @State private var detent: PresentationDetent = .large
    @State private var reminderEnabled = false
    @State private var reminderTime = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()

    var onSave: (String, String, Bool, Int, Int) -> Void

    private let icons = ["star.fill", "flame.fill", "book.fill", "figure.walk", "drop.fill", "heart.fill", "moon.fill", "bolt.fill"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Habit name", text: $title)
                        .focused($titleFocused)
                        .shake(trigger: shakeTrigger)
                        .submitLabel(.done)
                        .onSubmit { KeyboardDismiss.resign() }
                }
                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                        ForEach(icons, id: \.self) { name in
                            Button {
                                HapticPlayer.selection()
                                icon = name
                            } label: {
                                Image(systemName: name)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(icon == name ? Color("AppBackground") : Color("AppPrimary"))
                                    .frame(width: 48, height: 48)
                                    .background(icon == name ? Color("AppPrimary") : Color("AppSurface"))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
                Section("Reminder") {
                    Toggle("Daily reminder", isOn: $reminderEnabled)
                    if reminderEnabled {
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Color("AppBackground"))
            .dismissKeyboardOnTap()
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        KeyboardDismiss.resign()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else {
                            HapticPlayer.error()
                            SoundPlayer.error()
                            shakeTrigger += 1
                            return
                        }
                        let comps = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
                        KeyboardDismiss.resign()
                        onSave(trimmed, icon, reminderEnabled, comps.hour ?? 9, comps.minute ?? 0)
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        KeyboardDismiss.resign()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large], selection: $detent)
        .onChange(of: titleFocused) { focused in
            if focused {
                detent = .large
            }
        }
    }
}
