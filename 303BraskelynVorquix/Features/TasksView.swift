import SwiftUI

struct TasksView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var filter: TaskFilter = .today
    @State private var showAdd = false
    @State private var showSuccess = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                bannerHeader

                filterBar
                    .padding(.top, 14)
                    .padding(.bottom, 8)

                let items = store.filteredTasks(filter: filter)
                if items.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(items) { task in
                            TaskRowCard(task: task)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        store.deleteTask(task)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    Button {
                                        store.toggleTaskCompleted(task)
                                    } label: {
                                        Label(task.isCompleted ? "Undo" : "Done", systemImage: "checkmark")
                                    }
                                    .tint(Color("AppPrimary"))
                                }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }

            fabButton

            SuccessCheckmarkOverlay(isShowing: $showSuccess)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .allowsHitTesting(false)
        }
        .dismissKeyboardOnTap()
        .sheet(isPresented: $showAdd) {
            AddTaskSheet { title, notes, category, priority, dueDate in
                store.addTask(title: title, notes: notes, category: category, priority: priority, dueDate: dueDate)
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    showSuccess = true
                }
            }
        }
    }

    private var bannerHeader: some View {
        ZStack(alignment: .bottomLeading) {
            Image("banner_tasks")
                .resizable()
                .scaledToFill()
                .frame(height: 140)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [Color("AppBackground").opacity(0.1), Color("AppBackground").opacity(0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(alignment: .leading, spacing: 4) {
                Text("Task Priority")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text("Organize what matters most")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .frame(height: 140)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TaskFilter.allCases) { item in
                    Button {
                        HapticPlayer.selection()
                        SoundPlayer.tap()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            filter = item
                        }
                    } label: {
                        Text(item.rawValue)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(filter == item ? Color("AppBackground") : Color("AppTextSecondary"))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background {
                                Capsule()
                                    .fill(filter == item ? Color("AppPrimary") : Color("AppSurface"))
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "tray")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(Color("AppPrimary"))
            Text("No tasks here")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color("AppTextPrimary"))
            Text("Try another filter or add a task")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color("AppTextSecondary"))
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var fabButton: some View {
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
    }
}

struct TaskRowCard: View {
    @EnvironmentObject private var store: AppDataStore
    let task: TaskItem

    var body: some View {
        HStack(spacing: 12) {
            Button {
                store.toggleTaskCompleted(task)
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(task.isCompleted ? Color("AppPrimary") : Color("AppTextSecondary"))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .strikethrough(task.isCompleted, color: Color("AppTextSecondary"))
                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineLimit(2)
                }
                HStack(spacing: 8) {
                    Text(task.category)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color("AppAccent"))
                    Text("•")
                        .foregroundStyle(Color("AppTextSecondary"))
                    Text(task.dueDate, style: .date)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }

            Spacer(minLength: 0)

            Text(task.priority.rawValue)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(priorityColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(priorityColor.opacity(0.15))
                .clipShape(Capsule())
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color("AppBackground").opacity(0.45), radius: 8, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.12), lineWidth: 1)
        )
    }

    private var priorityColor: Color {
        switch task.priority {
        case .high: return Color("AppAccent")
        case .medium: return Color("AppPrimary")
        case .low: return Color("AppTextSecondary")
        }
    }
}

struct AddTaskSheet: View {
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedField: Field?
    @State private var title = ""
    @State private var notes = ""
    @State private var category = "General"
    @State private var priority: TaskPriority = .medium
    @State private var dueDate = Date()
    @State private var shakeTrigger = 0
    @State private var detent: PresentationDetent = .medium

    enum Field { case title, notes }

    var onSave: (String, String, String, TaskPriority, Date) -> Void

    private let categories = ["General", "Work", "Personal", "Health", "Study"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Task title", text: $title)
                        .focused($focusedField, equals: .title)
                        .shake(trigger: shakeTrigger)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .notes }
                    TextField("Quick note (optional)", text: $notes, axis: .vertical)
                        .focused($focusedField, equals: .notes)
                        .lineLimit(2...4)
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0).tag($0) }
                    }
                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases) { Text($0.rawValue).tag($0) }
                    }
                    DatePicker("Due date", selection: $dueDate, displayedComponents: .date)
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Color("AppBackground"))
            .dismissKeyboardOnTap()
            .navigationTitle("New Task")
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
                        KeyboardDismiss.resign()
                        onSave(trimmed, notes.trimmingCharacters(in: .whitespacesAndNewlines), category, priority, dueDate)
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
        .onChange(of: focusedField) { field in
            if field != nil {
                detent = .large
            }
        }
    }
}
