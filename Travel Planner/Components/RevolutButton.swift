//
//  RevolutButton.swift
//  Travel Planner
//

import SwiftUI

struct RevolutButton: View {
    let title: String
    let icon: String?
    let style: ButtonVariant
    let action: () -> Void

    enum ButtonVariant {
        case primary
        case secondary
        case ghost
        case destructive
    }

    init(
        _ title: String,
        icon: String? = nil,
        style: ButtonVariant = .primary,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.action = action
    }

    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            action()
        }) {
            HStack(spacing: 6) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(borderColor, lineWidth: style == .ghost ? 1 : 0)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: return AppColors.primaryBlue
        case .secondary: return AppColors.backgroundCard
        case .ghost: return .clear
        case .destructive: return AppColors.error
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary, .destructive: return .white
        case .secondary: return AppColors.textPrimary
        case .ghost: return AppColors.primaryBlue
        }
    }

    private var borderColor: Color {
        style == .ghost ? AppColors.primaryBlue.opacity(0.5) : .clear
    }
}

// Icon-only button
struct IconButton: View {
    let icon: String
    var size: CGFloat = 40
    var iconSize: CGFloat = 18
    var background: Color = AppColors.backgroundCard
    let action: () -> Void

    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: iconSize, weight: .medium))
                .foregroundStyle(AppColors.textPrimary)
                .frame(width: size, height: size)
                .background(background)
                .clipShape(Circle())
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// Floating Action Button
struct FABButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(AppColors.primaryBlue)
                .clipShape(Circle())
                .shadow(color: AppColors.primaryBlue.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

#Preview {
    ZStack {
        AppColors.backgroundPrimary.ignoresSafeArea()
        VStack(spacing: 12) {
            RevolutButton("Get Started", icon: "arrow.right", style: .primary) {}
            RevolutButton("Learn More", style: .secondary) {}
            RevolutButton("Cancel", style: .ghost) {}
            RevolutButton("Delete", icon: "trash", style: .destructive) {}

            HStack {
                IconButton(icon: "plus") {}
                FABButton(icon: "plus") {}
            }
        }
        .padding()
    }
}
