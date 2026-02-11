//
//  BudgetSummaryCard.swift
//  Travel Planner
//

import SwiftUI

struct BudgetSummaryCard: View {
    let budget: Budget?
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button(action: { onTap?() }) {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Total Budget")
                            .font(AppFonts.caption)
                            .foregroundStyle(AppColors.textSecondary)

                        if let budget = budget {
                            Text(budget.formattedRemaining)
                                .font(AppFonts.amountMedium)
                                .foregroundStyle(budget.isOverBudget ? AppColors.error : AppColors.textPrimary)
                        } else {
                            Text("No budget set")
                                .font(AppFonts.headline)
                                .foregroundStyle(AppColors.textSecondary)
                        }
                    }

                    Spacer()

                    if let budget = budget {
                        BudgetProgressRing(percentage: budget.percentageUsed)
                    }
                }

                if let budget = budget {
                    HStack {
                        BudgetStatItem(
                            title: "Spent",
                            amount: budget.formattedSpent,
                            color: AppColors.warning
                        )

                        Spacer()

                        BudgetStatItem(
                            title: "Total",
                            amount: budget.formattedTotal,
                            color: AppColors.textSecondary
                        )

                        Spacer()

                        BudgetStatItem(
                            title: "Remaining",
                            amount: budget.formattedRemaining,
                            color: budget.isOverBudget ? AppColors.error : AppColors.success
                        )
                    }
                }
            }
            .padding(20)
            .background(AppColors.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct BudgetStatItem: View {
    let title: String
    let amount: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(AppFonts.caption2)
                .foregroundStyle(AppColors.textTertiary)

            Text(amount)
                .font(AppFonts.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(color)
        }
    }
}

struct BudgetProgressRing: View {
    let percentage: Double

    private var progress: Double {
        min(percentage / 100, 1.0)
    }

    private var ringColor: Color {
        if percentage >= 100 {
            return AppColors.error
        } else if percentage >= 80 {
            return AppColors.warning
        }
        return AppColors.accentCyan
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppColors.backgroundSecondary, lineWidth: 6)
                .frame(width: 56, height: 56)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .frame(width: 56, height: 56)
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.5), value: progress)

            Text("\(Int(percentage))%")
                .font(AppFonts.caption)
                .fontWeight(.bold)
                .foregroundStyle(AppColors.textPrimary)
        }
    }
}

// Large budget card for budget view
struct BudgetCard: View {
    let budget: Budget
    let tripName: String
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button(action: { onTap?() }) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(tripName)
                            .font(AppFonts.headline)
                            .foregroundStyle(AppColors.textPrimary)

                        Text(budget.currency.name)
                            .font(AppFonts.caption)
                            .foregroundStyle(AppColors.textSecondary)
                    }

                    Spacer()

                    BudgetProgressRing(percentage: budget.percentageUsed)
                }

                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppColors.backgroundSecondary)
                            .frame(height: 8)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(progressColor)
                            .frame(width: geometry.size.width * min(budget.percentageUsed / 100, 1), height: 8)
                            .animation(.easeOut(duration: 0.5), value: budget.percentageUsed)
                    }
                }
                .frame(height: 8)

                HStack {
                    Text("Spent: \(budget.formattedSpent)")
                        .font(AppFonts.caption)
                        .foregroundStyle(AppColors.textSecondary)

                    Spacer()

                    Text("of \(budget.formattedTotal)")
                        .font(AppFonts.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
            .padding(20)
            .background(AppColors.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var progressColor: Color {
        if budget.percentageUsed >= 100 {
            return AppColors.error
        } else if budget.percentageUsed >= 80 {
            return AppColors.warning
        }
        return AppColors.success
    }
}

#Preview {
    ZStack {
        GradientBackground()
        VStack(spacing: 16) {
            BudgetSummaryCard(budget: {
                let b = Budget(total: 1500, currency: .usd)
                return b
            }())

            BudgetCard(budget: {
                let b = Budget(total: 2000, currency: .eur)
                return b
            }(), tripName: "Paris Trip")
        }
        .padding()
    }
}
