//
//  AddExpenseView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let trip: Trip

    @State private var title = ""
    @State private var amount: Double = 0
    @State private var selectedCategory: ExpenseCategory = .other
    @State private var date = Date()
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                ScrollView {
                    VStack(spacing: 24) {
                        // Amount input
                        amountSection

                        // Details
                        FormSection(title: "Details") {
                            FormTextField(
                                label: "Title",
                                placeholder: "Lunch at restaurant",
                                text: $title,
                                icon: "pencil"
                            )

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Date")
                                    .font(AppFonts.caption)
                                    .foregroundStyle(AppColors.textSecondary)

                                DatePicker(
                                    "",
                                    selection: $date,
                                    displayedComponents: [.date, .hourAndMinute]
                                )
                                .labelsHidden()
                                .tint(AppColors.primaryBlue)
                            }
                        }

                        // Category selection
                        FormSection(title: "Category") {
                            categorySelector
                        }

                        // Notes
                        FormSection(title: "Notes (Optional)") {
                            TextEditor(text: $notes)
                                .frame(minHeight: 80)
                                .padding(12)
                                .background(AppColors.backgroundSecondary)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .font(AppFonts.body)
                                .scrollContentBackground(.hidden)
                        }

                        // Save button
                        RevolutButton("Add Expense", icon: "plus", style: .primary) {
                            saveExpense()
                        }
                        .disabled(!isFormValid)
                        .opacity(isFormValid ? 1 : 0.6)

                        Spacer(minLength: 50)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Expense")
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

    private var amountSection: some View {
        VStack(spacing: 12) {
            Text(trip.budget?.currency.symbol ?? "$")
                .font(AppFonts.title2)
                .foregroundStyle(AppColors.textSecondary)

            TextField("0", value: $amount, format: .number)
                .font(AppFonts.amountLarge)
                .foregroundStyle(AppColors.textPrimary)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
        .padding(32)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var categorySelector: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            ForEach(ExpenseCategory.allCases) { category in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedCategory = category
                    }
                } label: {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(selectedCategory == category ? category.color : category.color.opacity(0.2))
                                .frame(width: 48, height: 48)

                            Image(systemName: category.icon)
                                .font(.system(size: 20))
                                .foregroundStyle(selectedCategory == category ? .white : category.color)
                        }

                        Text(category.rawValue)
                            .font(AppFonts.caption)
                            .foregroundStyle(selectedCategory == category ? AppColors.textPrimary : AppColors.textSecondary)
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(selectedCategory == category ? AppColors.backgroundSecondary : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty && amount > 0
    }

    private func saveExpense() {
        guard let budget = trip.budget else {
            // Create a budget if one doesn't exist
            let newBudget = Budget(total: 0, currency: .usd)
            trip.budget = newBudget
            addExpense(to: newBudget)
            return
        }

        addExpense(to: budget)
    }

    private func addExpense(to budget: Budget) {
        let expense = Expense(
            title: title.trimmingCharacters(in: .whitespaces),
            amount: amount,
            category: selectedCategory,
            date: date,
            notes: notes
        )

        budget.expenses.append(expense)
        dismiss()
    }
}

// Quick expense buttons for common amounts
struct QuickAmountButton: View {
    let amount: Double
    let currency: Currency
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(currency.format(amount))
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(AppColors.backgroundSecondary)
                .clipShape(Capsule())
        }
    }
}

#Preview {
    AddExpenseView(trip: Trip(name: "Safari", destination: "Uganda"))
}
