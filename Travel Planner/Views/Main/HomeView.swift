//
//  HomeView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Trip.startDate) private var trips: [Trip]
    @State private var showingAddTrip = false
    @State private var selectedTrip: Trip?
    @State private var selectedTab = 0

    private var upcomingTrips: [Trip] {
        trips.filter { $0.isUpcoming || $0.isOngoing }.prefix(5).map { $0 }
    }

    private var primaryBudget: Budget? {
        upcomingTrips.first?.budget
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header card with balance-style display
                    headerCard

                    // Quick Actions
                    QuickActionsRow { action in
                        handleQuickAction(action)
                    }
                    .padding(.horizontal)

                    // Upcoming trips
                    if !upcomingTrips.isEmpty {
                        tripsSection
                    }

                    // Budget overview
                    if primaryBudget != nil {
                        budgetSection
                    }

                    // Empty state
                    if trips.isEmpty {
                        emptyState
                    }

                    Spacer(minLength: 100)
                }
                .padding(.top, 8)
            }
            .background(AppColors.backgroundPrimary)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("Travel")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingAddTrip = true }) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(AppColors.primaryBlue)
                            .clipShape(Circle())
                    }
                }
            }
            .toolbarBackground(AppColors.backgroundPrimary, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showingAddTrip) {
                TripFormView(mode: .create)
            }
            .sheet(item: $selectedTrip) { trip in
                TripDetailView(trip: trip)
            }
        }
    }

    // MARK: - Header Card
    private var headerCard: some View {
        VStack(spacing: 16) {
            // Greeting
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(greeting)
                        .font(.system(size: 14))
                        .foregroundStyle(AppColors.textSecondary)

                    if let nextTrip = upcomingTrips.first {
                        Text(nextTrip.name)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                    } else {
                        Text("No upcoming trips")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                    }
                }
                Spacer()

                // Days counter
                if let days = upcomingTrips.first?.daysUntilTrip {
                    VStack(spacing: 2) {
                        Text("\(days)")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(AppColors.accentCyan)
                        Text("days")
                            .font(.system(size: 11))
                            .foregroundStyle(AppColors.textSecondary)
                    }
                    .frame(width: 60, height: 60)
                    .background(AppColors.backgroundCard)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }

            // Stats row
            HStack(spacing: 12) {
                StatPill(value: "\(trips.count)", label: "Trips", icon: "airplane")
                StatPill(value: "\(upcomingTrips.count)", label: "Upcoming", icon: "calendar")
                if let budget = primaryBudget {
                    StatPill(value: budget.currency.symbol + String(format: "%.0f", budget.remaining), label: "Left", icon: "creditcard")
                }
            }
        }
        .padding(16)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    // MARK: - Trips Section
    private var tripsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Upcoming")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                Spacer()
                NavigationLink(destination: TripsView()) {
                    Text("See all")
                        .font(.system(size: 13))
                        .foregroundStyle(AppColors.primaryBlue)
                }
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(upcomingTrips) { trip in
                        CompactTripCard(trip: trip) {
                            selectedTrip = trip
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    // MARK: - Budget Section
    private var budgetSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Budget")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
                .padding(.horizontal)

            if let budget = primaryBudget {
                CompactBudgetCard(budget: budget)
                    .padding(.horizontal)
            }
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "airplane.circle")
                .font(.system(size: 48))
                .foregroundStyle(AppColors.textTertiary)

            Text("Start planning")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)

            Text("Create your first trip to get started")
                .font(.system(size: 14))
                .foregroundStyle(AppColors.textSecondary)

            Button(action: { showingAddTrip = true }) {
                Text("Add Trip")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(AppColors.primaryBlue)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 40)
    }

    // MARK: - Quick Action Handler
    private func handleQuickAction(_ action: QuickAction) {
        switch action {
        case .budget:
            selectedTab = 2 // Switch to budget tab
        case .routes:
            selectedTab = 3 // Switch to map tab
        case .reminders:
            if let trip = upcomingTrips.first {
                selectedTrip = trip // Open trip to show reminders
            }
        case .itinerary:
            if let trip = upcomingTrips.first {
                selectedTrip = trip // Open trip to show itinerary
            }
        }
    }
}

// MARK: - Compact Components
struct StatPill: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundStyle(AppColors.textTertiary)
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(AppColors.textSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(AppColors.backgroundSecondary)
        .clipShape(Capsule())
    }
}

struct CompactTripCard: View {
    let trip: Trip
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Circle()
                        .fill(AppColors.primaryBlue)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "airplane")
                                .font(.system(size: 16))
                                .foregroundStyle(.white)
                        )

                    Spacer()

                    if let days = trip.daysUntilTrip {
                        Text("\(days)d")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AppColors.accentCyan)
                    }
                }

                Text(trip.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)

                Text(trip.destination)
                    .font(.system(size: 12))
                    .foregroundStyle(AppColors.textSecondary)
                    .lineLimit(1)

                Text(trip.formattedDateRange)
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(12)
            .frame(width: 150)
            .background(AppColors.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct CompactBudgetCard: View {
    let budget: Budget

    var body: some View {
        HStack(spacing: 16) {
            // Progress ring
            ZStack {
                Circle()
                    .stroke(AppColors.backgroundSecondary, lineWidth: 4)
                    .frame(width: 44, height: 44)

                Circle()
                    .trim(from: 0, to: min(budget.percentageUsed / 100, 1))
                    .stroke(progressColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 44, height: 44)
                    .rotationEffect(.degrees(-90))

                Text("\(Int(budget.percentageUsed))%")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(AppColors.textPrimary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Remaining")
                    .font(.system(size: 12))
                    .foregroundStyle(AppColors.textSecondary)
                Text(budget.formattedRemaining)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(budget.isOverBudget ? AppColors.error : AppColors.textPrimary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("Spent")
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.textTertiary)
                Text(budget.formattedSpent)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppColors.warning)
            }
        }
        .padding(14)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var progressColor: Color {
        if budget.percentageUsed >= 100 { return AppColors.error }
        if budget.percentageUsed >= 80 { return AppColors.warning }
        return AppColors.success
    }
}

#Preview {
    HomeView()
        .modelContainer(for: Trip.self, inMemory: true)
}
