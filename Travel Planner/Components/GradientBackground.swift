//
//  GradientBackground.swift
//  Travel Planner
//

import SwiftUI

struct GradientBackground: View {
    @Environment(\.colorScheme) var colorScheme

    var style: GradientStyle = .primary

    enum GradientStyle {
        case primary
        case subtle
        case sunset
        case dark
    }

    var body: some View {
        backgroundColor
            .ignoresSafeArea()
    }

    private var backgroundColor: Color {
        switch style {
        case .primary:
            return colorScheme == .dark ? AppColors.backgroundPrimary : AppColors.lightBackground
        case .subtle:
            return colorScheme == .dark ? AppColors.backgroundPrimary : AppColors.lightBackground
        case .sunset:
            return colorScheme == .dark ? AppColors.backgroundPrimary : AppColors.lightBackground
        case .dark:
            return AppColors.backgroundPrimary
        }
    }
}

#Preview {
    GradientBackground(style: .primary)
}
