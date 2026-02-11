//
//  Budget.swift
//  Travel Planner
//

import Foundation
import SwiftData

@Model
final class Budget {
    var id: UUID
    var total: Double
    var currencyCode: String

    var trip: Trip?

    @Relationship(deleteRule: .cascade, inverse: \Expense.budget)
    var expenses: [Expense]

    init(
        id: UUID = UUID(),
        total: Double = 0,
        currency: Currency = .usd
    ) {
        self.id = id
        self.total = total
        self.currencyCode = currency.rawValue
        self.expenses = []
    }

    var currency: Currency {
        get { Currency(rawValue: currencyCode) ?? .usd }
        set { currencyCode = newValue.rawValue }
    }

    var spent: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    var remaining: Double {
        total - spent
    }

    var percentageUsed: Double {
        guard total > 0 else { return 0 }
        return min((spent / total) * 100, 100)
    }

    var isOverBudget: Bool {
        spent > total
    }

    var formattedTotal: String {
        currency.format(total)
    }

    var formattedSpent: String {
        currency.format(spent)
    }

    var formattedRemaining: String {
        currency.format(remaining)
    }

    func expensesByCategory() -> [ExpenseCategory: Double] {
        var result: [ExpenseCategory: Double] = [:]
        for expense in expenses {
            let category = expense.expenseCategory
            result[category, default: 0] += expense.amount
        }
        return result
    }
}
