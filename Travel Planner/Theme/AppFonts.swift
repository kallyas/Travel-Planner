//
//  AppFonts.swift
//  Travel Planner
//

import SwiftUI

struct AppFonts {
    // MARK: - Display Fonts
    static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
    static let title = Font.system(size: 28, weight: .bold, design: .rounded)
    static let title2 = Font.system(size: 22, weight: .bold, design: .rounded)
    static let title3 = Font.system(size: 20, weight: .semibold, design: .rounded)

    // MARK: - Body Fonts
    static let headline = Font.system(size: 17, weight: .semibold, design: .default)
    static let body = Font.system(size: 17, weight: .regular, design: .default)
    static let callout = Font.system(size: 16, weight: .regular, design: .default)
    static let subheadline = Font.system(size: 15, weight: .regular, design: .default)

    // MARK: - Small Fonts
    static let footnote = Font.system(size: 13, weight: .regular, design: .default)
    static let caption = Font.system(size: 12, weight: .regular, design: .default)
    static let caption2 = Font.system(size: 11, weight: .regular, design: .default)

    // MARK: - Numeric Fonts (for amounts/budgets)
    static let amountLarge = Font.system(size: 48, weight: .bold, design: .rounded)
    static let amountMedium = Font.system(size: 32, weight: .bold, design: .rounded)
    static let amountSmall = Font.system(size: 24, weight: .semibold, design: .rounded)

    // MARK: - Button Fonts
    static let buttonPrimary = Font.system(size: 17, weight: .semibold, design: .default)
    static let buttonSecondary = Font.system(size: 15, weight: .medium, design: .default)
}

// MARK: - Text Style Modifiers
extension View {
    func largeTitleStyle() -> some View {
        self.font(AppFonts.largeTitle)
            .foregroundStyle(AppColors.textPrimary)
    }

    func titleStyle() -> some View {
        self.font(AppFonts.title)
            .foregroundStyle(AppColors.textPrimary)
    }

    func headlineStyle() -> some View {
        self.font(AppFonts.headline)
            .foregroundStyle(AppColors.textPrimary)
    }

    func bodyStyle() -> some View {
        self.font(AppFonts.body)
            .foregroundStyle(AppColors.textPrimary)
    }

    func secondaryStyle() -> some View {
        self.font(AppFonts.subheadline)
            .foregroundStyle(AppColors.textSecondary)
    }

    func amountStyle() -> some View {
        self.font(AppFonts.amountLarge)
            .foregroundStyle(AppColors.textPrimary)
    }
}
