//
//  BudgetViewModel.swift
//  Travel Planner
//

import Foundation
import SwiftData
import SwiftUI

@Observable
class BudgetViewModel {
    var selectedCategory: ExpenseCategory? = nil
    var dateRange: DateRange = .all

    enum DateRange: String, CaseIterable {
        case all = "All Time"
        case thisWeek = "This Week"
        case thisMonth = "This Month"
    }

    func filteredExpenses(_ expenses: [Expense]) -> [Expense] {
        var result = expenses

        // Filter by category
        if let category = selectedCategory {
            result = result.filter { $0.expenseCategory == category }
        }

        // Filter by date range
        let now = Date()
        switch dateRange {
        case .all:
            break
        case .thisWeek:
            let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now
            result = result.filter { $0.date >= weekAgo }
        case .thisMonth:
            let monthAgo = Calendar.current.date(byAdding: .month, value: -1, to: now) ?? now
            result = result.filter { $0.date >= monthAgo }
        }

        return result.sorted { $0.date > $1.date }
    }

    func addExpense(
        title: String,
        amount: Double,
        category: ExpenseCategory,
        date: Date,
        notes: String,
        to budget: Budget,
        context: ModelContext
    ) {
        let expense = Expense(
            title: title,
            amount: amount,
            category: category,
            date: date,
            notes: notes
        )

        budget.expenses.append(expense)

        do {
            try context.save()
        } catch {
            print("Failed to save expense: \(error)")
        }
    }

    func deleteExpense(_ expense: Expense, from budget: Budget, context: ModelContext) {
        if let index = budget.expenses.firstIndex(where: { $0.id == expense.id }) {
            budget.expenses.remove(at: index)
            context.delete(expense)
        }

        do {
            try context.save()
        } catch {
            print("Failed to delete expense: \(error)")
        }
    }

    func totalByCategory(_ expenses: [Expense]) -> [(category: ExpenseCategory, amount: Double)] {
        var totals: [ExpenseCategory: Double] = [:]

        for expense in expenses {
            totals[expense.expenseCategory, default: 0] += expense.amount
        }

        return totals.map { ($0.key, $0.value) }
            .sorted { $0.amount > $1.amount }
    }
}
