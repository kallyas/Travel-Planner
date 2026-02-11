//
//  RemindersView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData

struct AddReminderView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let trip: Trip

    @State private var title = ""
    @State private var notes = ""
    @State private var dueDate = Date()
    @State private var enableNotification = true

    private let notificationService = NotificationService.shared

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                ScrollView {
                    VStack(spacing: 24) {
                        FormSection(title: "Reminder Details") {
                            FormTextField(
                                label: "Title",
                                placeholder: "Pack passport",
                                text: $title,
                                icon: "bell"
                            )

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes (Optional)")
                                    .font(AppFonts.caption)
                                    .foregroundStyle(AppColors.textSecondary)

                                TextEditor(text: $notes)
                                    .frame(minHeight: 80)
                                    .padding(12)
                                    .background(AppColors.backgroundSecondary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .font(AppFonts.body)
                                    .scrollContentBackground(.hidden)
                            }
                        }

                        FormSection(title: "Due Date") {
                            DatePicker(
                                "Due",
                                selection: $dueDate,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .tint(AppColors.primaryBlue)
                        }

                        FormSection(title: "Notification") {
                            Toggle(isOn: $enableNotification) {
                                HStack(spacing: 12) {
                                    Image(systemName: "bell.badge")
                                        .foregroundStyle(AppColors.primaryBlue)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Enable Notification")
                                            .font(AppFonts.subheadline)
                                            .foregroundStyle(AppColors.textPrimary)

                                        Text("Get reminded at the due time")
                                            .font(AppFonts.caption)
                                            .foregroundStyle(AppColors.textSecondary)
                                    }
                                }
                            }
                            .tint(AppColors.primaryBlue)
                        }

                        RevolutButton("Add Reminder", icon: "plus", style: .primary) {
                            saveReminder()
                        }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                        .opacity(title.trimmingCharacters(in: .whitespaces).isEmpty ? 0.6 : 1)

                        Spacer(minLength: 50)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
    }

    private func saveReminder() {
        let reminder = Reminder(
            title: title.trimmingCharacters(in: .whitespaces),
            notes: notes,
            dueDate: dueDate,
            notificationEnabled: enableNotification
        )

        trip.reminders.append(reminder)

        // Schedule notification
        if enableNotification {
            Task {
                await notificationService.scheduleReminder(reminder)
            }
        }

        dismiss()
    }
}

struct EditReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var reminder: Reminder

    @State private var title: String
    @State private var notes: String
    @State private var dueDate: Date
    @State private var enableNotification: Bool

    private let notificationService = NotificationService.shared

    init(reminder: Reminder) {
        self.reminder = reminder
        _title = State(initialValue: reminder.title)
        _notes = State(initialValue: reminder.notes)
        _dueDate = State(initialValue: reminder.dueDate)
        _enableNotification = State(initialValue: reminder.notificationEnabled)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                ScrollView {
                    VStack(spacing: 24) {
                        FormSection(title: "Reminder Details") {
                            FormTextField(
                                label: "Title",
                                placeholder: "Pack passport",
                                text: $title,
                                icon: "bell"
                            )

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes")
                                    .font(AppFonts.caption)
                                    .foregroundStyle(AppColors.textSecondary)

                                TextEditor(text: $notes)
                                    .frame(minHeight: 80)
                                    .padding(12)
                                    .background(AppColors.backgroundSecondary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .font(AppFonts.body)
                                    .scrollContentBackground(.hidden)
                            }
                        }

                        FormSection(title: "Due Date") {
                            DatePicker(
                                "Due",
                                selection: $dueDate,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .tint(AppColors.primaryBlue)
                        }

                        FormSection(title: "Notification") {
                            Toggle(isOn: $enableNotification) {
                                HStack(spacing: 12) {
                                    Image(systemName: "bell.badge")
                                        .foregroundStyle(AppColors.primaryBlue)

                                    Text("Enable Notification")
                                        .font(AppFonts.subheadline)
                                        .foregroundStyle(AppColors.textPrimary)
                                }
                            }
                            .tint(AppColors.primaryBlue)
                        }

                        RevolutButton("Save Changes", icon: "checkmark", style: .primary) {
                            saveChanges()
                        }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)

                        Spacer(minLength: 50)
                    }
                    .padding()
                }
            }
            .navigationTitle("Edit Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
    }

    private func saveChanges() {
        reminder.title = title.trimmingCharacters(in: .whitespaces)
        reminder.notes = notes
        reminder.dueDate = dueDate
        reminder.notificationEnabled = enableNotification

        // Update notification
        notificationService.cancelReminder(reminder)
        if enableNotification {
            Task {
                await notificationService.scheduleReminder(reminder)
            }
        }

        dismiss()
    }
}

// All reminders view (standalone)
struct AllRemindersView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var trips: [Trip]

    private var allReminders: [(reminder: Reminder, tripName: String)] {
        trips.flatMap { trip in
            trip.reminders.map { (reminder: $0, tripName: trip.name) }
        }
        .sorted { $0.reminder.dueDate < $1.reminder.dueDate }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                if allReminders.isEmpty {
                    emptyState
                } else {
                    remindersList
                }
            }
            .navigationTitle("All Reminders")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bell.slash")
                .font(.system(size: 48))
                .foregroundStyle(AppColors.textTertiary)

            Text("No reminders")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textSecondary)

            Text("Add reminders from your trip details")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.textTertiary)
        }
    }

    private var remindersList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(allReminders, id: \.reminder.id) { item in
                    ReminderFullRow(reminder: item.reminder, tripName: item.tripName)
                }
            }
            .padding()
        }
    }
}

struct ReminderFullRow: View {
    @Bindable var reminder: Reminder
    let tripName: String

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation {
                    reminder.isCompleted.toggle()
                }
            } label: {
                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(reminder.isCompleted ? AppColors.success : AppColors.textSecondary)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .font(AppFonts.subheadline)
                    .foregroundStyle(AppColors.textPrimary)
                    .strikethrough(reminder.isCompleted)

                HStack(spacing: 8) {
                    Text(tripName)
                        .font(AppFonts.caption)
                        .foregroundStyle(AppColors.primaryBlue)

                    Text("•")
                        .foregroundStyle(AppColors.textTertiary)

                    Text(reminder.relativeDueDate)
                        .font(AppFonts.caption)
                        .foregroundStyle(reminder.isOverdue ? AppColors.error : AppColors.textSecondary)
                }
            }

            Spacer()

            if reminder.notificationEnabled && !reminder.isCompleted {
                Image(systemName: "bell.fill")
                    .font(.caption)
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
        .padding(16)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    AddReminderView(trip: Trip(name: "Safari", destination: "Uganda"))
}
