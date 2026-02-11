//
//  TripDetailView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData

struct TripDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var trip: Trip

    @State private var selectedTab = 0
    @State private var showingEditSheet = false
    @State private var showingDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                VStack(spacing: 0) {
                    // Header
                    tripHeader

                    // Tab selector
                    tabSelector

                    // Tab content
                    TabView(selection: $selectedTab) {
                        ItineraryTabView(trip: trip)
                            .tag(0)

                        BudgetTabView(trip: trip)
                            .tag(1)

                        TripMapView(trip: trip)
                            .tag(2)

                        RemindersTabView(trip: trip)
                            .tag(3)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundStyle(AppColors.textSecondary)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showingEditSheet = true
                        } label: {
                            Label("Edit Trip", systemImage: "pencil")
                        }

                        Button(role: .destructive) {
                            showingDeleteConfirmation = true
                        } label: {
                            Label("Delete Trip", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(AppColors.textPrimary)
                    }
                }
            }
            .sheet(isPresented: $showingEditSheet) {
                TripFormView(mode: .edit, trip: trip)
            }
            .confirmationDialog(
                "Delete Trip",
                isPresented: $showingDeleteConfirmation
            ) {
                Button("Delete", role: .destructive) {
                    modelContext.delete(trip)
                    dismiss()
                }
            } message: {
                Text("Are you sure you want to delete this trip? This action cannot be undone.")
            }
        }
    }

    private var tripHeader: some View {
        VStack(spacing: 12) {
            // Status badge
            HStack {
                BadgeView(
                    text: trip.isOngoing ? "Active" : (trip.isUpcoming ? "Upcoming" : "Completed"),
                    color: trip.isOngoing ? AppColors.success : (trip.isUpcoming ? AppColors.primaryBlue : AppColors.textSecondary)
                )

                Spacer()

                if let days = trip.daysUntilTrip {
                    Text("\(days) days away")
                        .font(AppFonts.caption)
                        .foregroundStyle(AppColors.accentCyan)
                }
            }

            // Trip name and destination
            VStack(alignment: .leading, spacing: 4) {
                Text(trip.name)
                    .font(AppFonts.title)
                    .foregroundStyle(AppColors.textPrimary)

                HStack(spacing: 4) {
                    Image(systemName: "mappin")
                    Text(trip.destination)
                }
                .font(AppFonts.subheadline)
                .foregroundStyle(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Date and duration
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                    Text(trip.formattedDateRange)
                }
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.textTertiary)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                    Text("\(trip.duration) days")
                }
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.textTertiary)
            }
        }
        .padding()
        .background(AppColors.backgroundCard)
    }

    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, tab in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTab = index
                    }
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 20))

                        Text(tab.title)
                            .font(AppFonts.caption)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(selectedTab == index ? AppColors.primaryBlue : AppColors.textSecondary)
                    .overlay(alignment: .bottom) {
                        if selectedTab == index {
                            Rectangle()
                                .fill(AppColors.primaryBlue)
                                .frame(height: 3)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
        .padding(.horizontal)
        .background(AppColors.backgroundCard)
    }

    private var tabs: [(title: String, icon: String)] {
        [
            ("Itinerary", "list.bullet.clipboard"),
            ("Budget", "creditcard"),
            ("Map", "map"),
            ("Reminders", "bell")
        ]
    }
}

// MARK: - Itinerary Tab
struct ItineraryTabView: View {
    @Bindable var trip: Trip
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddItem = false

    var body: some View {
        ZStack {
            if trip.itineraryItems.isEmpty {
                emptyState
            } else {
                itineraryList
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    FABButton(icon: "plus") {
                        showingAddItem = true
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showingAddItem) {
            AddItineraryItemView(trip: trip)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "list.bullet.clipboard")
                .font(.system(size: 48))
                .foregroundStyle(AppColors.textTertiary)

            Text("No itinerary items yet")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textSecondary)

            Text("Add activities, visits, and events")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.textTertiary)
        }
    }

    private var itineraryList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(groupedItems.keys.sorted(), id: \.self) { date in
                    Section {
                        ForEach(groupedItems[date] ?? []) { item in
                            ItineraryItemRow(item: item)
                        }
                    } header: {
                        Text(date.formatted(.dateTime.weekday(.wide).month().day()))
                            .font(AppFonts.headline)
                            .foregroundStyle(AppColors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 8)
                    }
                }
            }
            .padding()
        }
    }

    private var groupedItems: [Date: [ItineraryItem]] {
        Dictionary(grouping: trip.itineraryItems) { item in
            Calendar.current.startOfDay(for: item.date)
        }
    }
}

struct ItineraryItemRow: View {
    let item: ItineraryItem

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(item.isCompleted ? AppColors.success : AppColors.primaryBlue)
                .frame(width: 12, height: 12)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(AppFonts.subheadline)
                    .foregroundStyle(AppColors.textPrimary)
                    .strikethrough(item.isCompleted)

                if let timeRange = item.formattedTimeRange {
                    Text(timeRange)
                        .font(AppFonts.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }

                if !item.location.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin")
                        Text(item.location)
                    }
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.textTertiary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(AppColors.textTertiary)
        }
        .padding(12)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Budget Tab
struct BudgetTabView: View {
    @Bindable var trip: Trip
    @State private var showingAddExpense = false

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let budget = trip.budget {
                        BudgetSummaryCard(budget: budget)

                        // Expenses by category
                        if !budget.expenses.isEmpty {
                            ExpensesByCategoryView(budget: budget)
                            RecentExpensesView(budget: budget)
                        }
                    } else {
                        noBudgetState
                    }
                }
                .padding()
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    FABButton(icon: "plus") {
                        showingAddExpense = true
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showingAddExpense) {
            AddExpenseView(trip: trip)
        }
    }

    private var noBudgetState: some View {
        VStack(spacing: 16) {
            Image(systemName: "creditcard")
                .font(.system(size: 48))
                .foregroundStyle(AppColors.textTertiary)

            Text("No budget set")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textSecondary)

            Text("Add a budget to track your expenses")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.textTertiary)
        }
        .frame(maxHeight: .infinity)
    }
}

// MARK: - Map Tab
struct TripMapView: View {
    let trip: Trip

    var body: some View {
        MapView(destination: trip.destination)
    }
}

// MARK: - Reminders Tab
struct RemindersTabView: View {
    @Bindable var trip: Trip
    @State private var showingAddReminder = false

    var body: some View {
        ZStack {
            if trip.reminders.isEmpty {
                emptyState
            } else {
                remindersList
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    FABButton(icon: "plus") {
                        showingAddReminder = true
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showingAddReminder) {
            AddReminderView(trip: trip)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bell")
                .font(.system(size: 48))
                .foregroundStyle(AppColors.textTertiary)

            Text("No reminders yet")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textSecondary)

            Text("Add reminders for important tasks")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.textTertiary)
        }
    }

    private var remindersList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(trip.reminders.sorted { $0.dueDate < $1.dueDate }) { reminder in
                    ReminderRow(reminder: reminder)
                }
            }
            .padding()
        }
    }
}

struct ReminderRow: View {
    @Bindable var reminder: Reminder
    @Environment(\.modelContext) private var modelContext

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

                Text(reminder.relativeDueDate)
                    .font(AppFonts.caption)
                    .foregroundStyle(reminder.isOverdue ? AppColors.error : AppColors.textSecondary)
            }

            Spacer()

            if reminder.notificationEnabled {
                Image(systemName: "bell.fill")
                    .font(.caption)
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
        .padding(12)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    TripDetailView(trip: Trip(
        name: "Safari Adventure",
        destination: "Murchison Falls, Uganda",
        startDate: Date().addingTimeInterval(86400 * 7),
        endDate: Date().addingTimeInterval(86400 * 14)
    ))
}
