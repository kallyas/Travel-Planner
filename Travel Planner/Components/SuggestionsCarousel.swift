//
//  SuggestionsCarousel.swift
//  Travel Planner
//

import SwiftUI

enum QuickAction: String, CaseIterable, Identifiable {
    case budget = "Budget"
    case routes = "Routes"
    case reminders = "Reminders"
    case itinerary = "Itinerary"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .budget: return "creditcard.fill"
        case .routes: return "map.fill"
        case .reminders: return "bell.fill"
        case .itinerary: return "list.clipboard.fill"
        }
    }

    var color: Color {
        switch self {
        case .budget: return Color(hex: "5856D6")
        case .routes: return Color(hex: "FF9500")
        case .reminders: return Color(hex: "007AFF")
        case .itinerary: return Color(hex: "34C759")
        }
    }
}

struct QuickActionsRow: View {
    let onActionTap: (QuickAction) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(QuickAction.allCases) { action in
                QuickActionButton(action: action) {
                    onActionTap(action)
                }
                if action != QuickAction.allCases.last {
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 4)
    }
}

struct QuickActionButton: View {
    let action: QuickAction
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            onTap()
        }) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(action.color.opacity(0.15))
                        .frame(width: 52, height: 52)

                    Image(systemName: action.icon)
                        .font(.system(size: 22))
                        .foregroundStyle(action.color)
                }

                Text(action.rawValue)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        AppColors.backgroundPrimary.ignoresSafeArea()
        QuickActionsRow { action in
            print("Tapped \(action.rawValue)")
        }
        .padding()
    }
}
