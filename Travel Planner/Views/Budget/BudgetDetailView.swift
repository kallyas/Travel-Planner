//
//  BudgetDetailView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData
import Charts

struct BudgetDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var trip: Trip
    @State private var viewModel = BudgetViewModel()
    @State private var showingAddExpense = false
    @State private var expenseToDelete: Expense?

    private var budget: Budget? {
        trip.budget
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                if let budget = budget {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            // Budget summary
                            budgetSummarySection(budget)

                            // Category breakdown
                            categoryBreakdownSection(budget)

                            // Recent expenses
                            expensesSection(budget)

                            Spacer(minLength: 100)
                        }
                        .padding()
                    }
                } else {
                    noBudgetView
                }

                // FAB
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
            .navigationTitle(trip.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundStyle(AppColors.textSecondary)
                }
            }
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView(trip: trip)
            }
        }
    }

    private func budgetSummarySection(_ budget: Budget) -> some View {
        VStack(spacing: 20) {
            // Main amount
            VStack(spacing: 4) {
                Text("Remaining")
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.textSecondary)

                Text(budget.formattedRemaining)
                    .font(AppFonts.amountLarge)
                    .foregroundStyle(budget.isOverBudget ? AppColors.error : AppColors.accentCyan)
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(AppColors.backgroundSecondary)
                        .frame(height: 12)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(progressColor(for: budget))
                        .frame(width: geometry.size.width * min(budget.percentageUsed / 100, 1), height: 12)
                        .animation(.easeOut(duration: 0.5), value: budget.percentageUsed)
                }
            }
            .frame(height: 12)

            // Stats row
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Spent")
                        .font(AppFonts.caption2)
                        .foregroundStyle(AppColors.textTertiary)

                    Text(budget.formattedSpent)
                        .font(AppFonts.headline)
                        .foregroundStyle(AppColors.warning)
                }

                Spacer()

                VStack(alignment: .center, spacing: 4) {
                    Text("Daily Avg")
                        .font(AppFonts.caption2)
                        .foregroundStyle(AppColors.textTertiary)

                    Text(budget.currency.format(dailyAverage(budget)))
                        .font(AppFonts.headline)
                        .foregroundStyle(AppColors.textPrimary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Budget")
                        .font(AppFonts.caption2)
                        .foregroundStyle(AppColors.textTertiary)

                    Text(budget.formattedTotal)
                        .font(AppFonts.headline)
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
        .padding(20)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func categoryBreakdownSection(_ budget: Budget) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("By Category")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            ForEach(viewModel.totalByCategory(budget.expenses), id: \.category) { item in
                CategoryRow(
                    category: item.category,
                    amount: budget.currency.format(item.amount),
                    percentage: budget.spent > 0 ? (item.amount / budget.spent) * 100 : 0
                )
            }

            if budget.expenses.isEmpty {
                Text("No expenses recorded yet")
                    .font(AppFonts.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        .padding(20)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func expensesSection(_ budget: Budget) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Expenses")
                    .font(AppFonts.headline)
                    .foregroundStyle(AppColors.textPrimary)

                Spacer()

                Text("\(budget.expenses.count) items")
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }

            if budget.expenses.isEmpty {
                Text("No expenses yet. Tap + to add one.")
                    .font(AppFonts.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                ForEach(budget.expenses.sorted { $0.date > $1.date }.prefix(10)) { expense in
                    ExpenseRow(expense: expense, currency: budget.currency)
                        .contextMenu {
                            Button(role: .destructive) {
                                viewModel.deleteExpense(expense, from: budget, context: modelContext)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
        }
        .padding(20)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var noBudgetView: some View {
        VStack(spacing: 16) {
            Image(systemName: "creditcard")
                .font(.system(size: 48))
                .foregroundStyle(AppColors.textTertiary)

            Text("No budget set for this trip")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textSecondary)
        }
    }

    private func progressColor(for budget: Budget) -> Color {
        if budget.percentageUsed >= 100 {
            return AppColors.error
        } else if budget.percentageUsed >= 80 {
            return AppColors.warning
        }
        return AppColors.success
    }

    private func dailyAverage(_ budget: Budget) -> Double {
        let days = max(trip.duration, 1)
        return budget.spent / Double(days)
    }
}

struct CategoryRow: View {
    let category: ExpenseCategory
    let amount: String
    let percentage: Double

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(category.color.opacity(0.2))
                    .frame(width: 40, height: 40)

                Image(systemName: category.icon)
                    .foregroundStyle(category.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(category.rawValue)
                    .font(AppFonts.subheadline)
                    .foregroundStyle(AppColors.textPrimary)

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(AppColors.backgroundSecondary)
                            .frame(height: 4)

                        RoundedRectangle(cornerRadius: 2)
                            .fill(category.color)
                            .frame(width: geometry.size.width * (percentage / 100), height: 4)
                    }
                }
                .frame(height: 4)
            }

            Text(amount)
                .font(AppFonts.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(AppColors.textPrimary)
        }
    }
}

struct ExpenseRow: View {
    let expense: Expense
    let currency: Currency

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(expense.expenseCategory.color.opacity(0.2))
                    .frame(width: 36, height: 36)

                Image(systemName: expense.expenseCategory.icon)
                    .font(.caption)
                    .foregroundStyle(expense.expenseCategory.color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.title)
                    .font(AppFonts.subheadline)
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)

                Text(expense.date.formatted(.dateTime.month().day()))
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.textTertiary)
            }

            Spacer()

            Text(currency.format(expense.amount))
                .font(AppFonts.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(AppColors.textPrimary)
        }
    }
}

struct ExpensesByCategoryView: View {
    let budget: Budget

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By Category")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            ForEach(categoryTotals, id: \.category) { item in
                CategoryRow(
                    category: item.category,
                    amount: budget.currency.format(item.amount),
                    percentage: budget.spent > 0 ? (item.amount / budget.spent) * 100 : 0
                )
            }
        }
        .padding(20)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var categoryTotals: [(category: ExpenseCategory, amount: Double)] {
        var totals: [ExpenseCategory: Double] = [:]

        for expense in budget.expenses {
            totals[expense.expenseCategory, default: 0] += expense.amount
        }

        return totals.map { ($0.key, $0.value) }
            .sorted { $0.amount > $1.amount }
    }
}

struct RecentExpensesView: View {
    let budget: Budget

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Expenses")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            ForEach(budget.expenses.sorted { $0.date > $1.date }.prefix(5)) { expense in
                ExpenseRow(expense: expense, currency: budget.currency)
            }
        }
        .padding(20)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    BudgetDetailView(trip: Trip(name: "Safari", destination: "Uganda"))
}
