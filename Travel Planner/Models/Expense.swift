//
//  Expense.swift
//  Travel Planner
//

import Foundation
import SwiftData
import SwiftUI

enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case food = "Food"
    case transport = "Transport"
    case accommodation = "Accommodation"
    case activities = "Activities"
    case shopping = "Shopping"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .accommodation: return "bed.double.fill"
        case .activities: return "figure.hiking"
        case .shopping: return "bag.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .food: return AppColors.categoryFood
        case .transport: return AppColors.categoryTransport
        case .accommodation: return AppColors.categoryAccommodation
        case .activities: return AppColors.categoryActivities
        case .shopping: return AppColors.categoryShopping
        case .other: return AppColors.categoryOther
        }
    }
}

@Model
final class Expense {
    var id: UUID
    var title: String
    var amount: Double
    var categoryRaw: String
    var date: Date
    var notes: String

    var budget: Budget?

    init(
        id: UUID = UUID(),
        title: String = "",
        amount: Double = 0,
        category: ExpenseCategory = .other,
        date: Date = Date(),
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.categoryRaw = category.rawValue
        self.date = date
        self.notes = notes
    }

    var expenseCategory: ExpenseCategory {
        get { ExpenseCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
}
