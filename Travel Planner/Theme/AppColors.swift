//
//  AppColors.swift
//  Travel Planner
//

import SwiftUI

struct AppColors {
    // MARK: - Primary Colors (Revolut-inspired)
    static let primaryBlue = Color(hex: "0666EB")
    static let primaryPurple = Color(hex: "6B4EFF")
    static let accentCyan = Color(hex: "00D4AA")

    // MARK: - Accent Colors (solid, no gradients)
    static let primaryAccent = primaryBlue

    // MARK: - Background Colors
    static let backgroundPrimary = Color(hex: "0A0A0F")
    static let backgroundSecondary = Color(hex: "1A1A2E")
    static let backgroundCard = Color(hex: "1E1E2D")

    // MARK: - Light Mode Backgrounds
    static let lightBackground = Color(hex: "F5F5F7")
    static let lightCard = Color.white

    // MARK: - Text Colors
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: "8E8E93")
    static let textTertiary = Color(hex: "636366")

    // MARK: - Category Colors
    static let categoryFood = Color(hex: "FF9500")
    static let categoryTransport = Color(hex: "5856D6")
    static let categoryAccommodation = Color(hex: "34C759")
    static let categoryActivities = Color(hex: "FF2D55")
    static let categoryShopping = Color(hex: "AF52DE")
    static let categoryOther = Color(hex: "8E8E93")

    // MARK: - Semantic Colors
    static let success = Color(hex: "34C759")
    static let warning = Color(hex: "FF9500")
    static let error = Color(hex: "FF3B30")
    static let info = Color(hex: "5AC8FA")

    // MARK: - Adaptive Colors
    static func background(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? backgroundPrimary : lightBackground
    }

    static func cardBackground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? backgroundCard : lightCard
    }
}

// MARK: - Color Extension for Hex Support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
