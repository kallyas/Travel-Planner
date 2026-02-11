//
//  BudgetView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData
import Charts

struct BudgetView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var trips: [Trip]
    @State private var selectedTrip: Trip?

    private var tripsWithBudgets: [Trip] {
        trips.filter { $0.budget != nil }
    }

    private var totalBudget: Double {
        tripsWithBudgets.compactMap { $0.budget?.total }.reduce(0, +)
    }

    private var totalSpent: Double {
        tripsWithBudgets.compactMap { $0.budget?.spent }.reduce(0, +)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Overall summary
                        overallSummaryCard

                        if !tripsWithBudgets.isEmpty {
                            // Spending chart
                            spendingChartCard

                            // Trip budgets
                            tripBudgetsSection
                        } else {
                            emptyStateView
                        }

                        Spacer(minLength: 100)
                    }
                    .padding()
                }
            }
            .navigationTitle("Budget")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppColors.backgroundPrimary, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(item: $selectedTrip) { trip in
                BudgetDetailView(trip: trip)
            }
        }
    }

    private var overallSummaryCard: some View {
        VStack(spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Remaining")
                        .font(AppFonts.caption)
                        .foregroundStyle(AppColors.textSecondary)

                    Text(Currency.usd.format(totalBudget - totalSpent))
                        .font(AppFonts.amountMedium)
                        .foregroundStyle(totalSpent > totalBudget ? AppColors.error : AppColors.textPrimary)
                }

                Spacer()

                BudgetProgressRing(percentage: totalBudget > 0 ? (totalSpent / totalBudget) * 100 : 0)
            }

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Spent")
                        .font(AppFonts.caption2)
                        .foregroundStyle(AppColors.textTertiary)

                    Text(Currency.usd.format(totalSpent))
                        .font(AppFonts.headline)
                        .foregroundStyle(AppColors.warning)
                }

                Spacer()

                VStack(alignment: .center, spacing: 4) {
                    Text("Trips")
                        .font(AppFonts.caption2)
                        .foregroundStyle(AppColors.textTertiary)

                    Text("\(tripsWithBudgets.count)")
                        .font(AppFonts.headline)
                        .foregroundStyle(AppColors.textPrimary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Total Budget")
                        .font(AppFonts.caption2)
                        .foregroundStyle(AppColors.textTertiary)

                    Text(Currency.usd.format(totalBudget))
                        .font(AppFonts.headline)
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
        .padding(20)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var spendingChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Spending by Category")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            if #available(iOS 17.0, *) {
                Chart {
                    ForEach(categoryTotals, id: \.category) { item in
                        SectorMark(
                            angle: .value("Amount", item.amount),
                            innerRadius: .ratio(0.6),
                            angularInset: 2
                        )
                        .foregroundStyle(item.category.color)
                        .cornerRadius(4)
                    }
                }
                .frame(height: 200)
            }

            // Legend
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(categoryTotals, id: \.category) { item in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(item.category.color)
                            .frame(width: 10, height: 10)

                        Text(item.category.rawValue)
                            .font(AppFonts.caption)
                            .foregroundStyle(AppColors.textSecondary)

                        Spacer()

                        Text(Currency.usd.format(item.amount))
                            .font(AppFonts.caption)
                            .foregroundStyle(AppColors.textPrimary)
                    }
                }
            }
        }
        .padding(20)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var categoryTotals: [(category: ExpenseCategory, amount: Double)] {
        var totals: [ExpenseCategory: Double] = [:]

        for trip in tripsWithBudgets {
            if let budget = trip.budget {
                for expense in budget.expenses {
                    totals[expense.expenseCategory, default: 0] += expense.amount
                }
            }
        }

        return totals.map { ($0.key, $0.value) }
            .sorted { $0.amount > $1.amount }
    }

    private var tripBudgetsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trip Budgets")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            ForEach(tripsWithBudgets) { trip in
                if let budget = trip.budget {
                    BudgetCard(budget: budget, tripName: trip.name) {
                        selectedTrip = trip
                    }
                }
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "creditcard.circle")
                .font(.system(size: 80))
                .foregroundStyle(AppColors.textTertiary)

            VStack(spacing: 8) {
                Text("No Budgets Yet")
                    .font(AppFonts.title2)
                    .foregroundStyle(AppColors.textPrimary)

                Text("Create a trip with a budget to start tracking expenses")
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 60)
    }
}

#Preview {
    BudgetView()
        .modelContainer(for: Trip.self, inMemory: true)
}
