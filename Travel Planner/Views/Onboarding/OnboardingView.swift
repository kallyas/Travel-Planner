//
//  OnboardingView.swift
//  Travel Planner
//

import SwiftUI

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let gradient: [Color]
}

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Plan Your Adventures",
            subtitle: "Create detailed trip itineraries with ease. Organize destinations, activities, and schedules all in one place.",
            icon: "airplane.departure",
            gradient: [Color(hex: "667EEA"), Color(hex: "764BA2")]
        ),
        OnboardingPage(
            title: "Track Your Budget",
            subtitle: "Stay on top of your travel expenses. Set budgets, track spending by category, and never overspend again.",
            icon: "creditcard.fill",
            gradient: [Color(hex: "F093FB"), Color(hex: "F5576C")]
        ),
        OnboardingPage(
            title: "Navigate Smart",
            subtitle: "Find the best routes and avoid traffic. Get directions to all your destinations with real-time updates.",
            icon: "map.fill",
            gradient: [Color(hex: "4FACFE"), Color(hex: "00F2FE")]
        ),
        OnboardingPage(
            title: "Never Miss a Thing",
            subtitle: "Set reminders for flights, reservations, and important tasks. Stay organized throughout your journey.",
            icon: "bell.badge.fill",
            gradient: [Color(hex: "43E97B"), Color(hex: "38F9D7")]
        )
    ]

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        completeOnboarding()
                    }
                    .font(AppFonts.buttonSecondary)
                    .foregroundStyle(AppColors.textSecondary)
                    .padding()
                }

                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                        OnboardingPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)

                // Page indicators
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? AppColors.primaryBlue : AppColors.textTertiary)
                            .frame(width: index == currentPage ? 10 : 8, height: index == currentPage ? 10 : 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 32)

                // Action button
                VStack(spacing: 12) {
                    RevolutButton(
                        currentPage == pages.count - 1 ? "Get Started" : "Continue",
                        icon: currentPage == pages.count - 1 ? "arrow.right" : nil,
                        style: .primary
                    ) {
                        if currentPage == pages.count - 1 {
                            completeOnboarding()
                        } else {
                            withAnimation {
                                currentPage += 1
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }

    private func completeOnboarding() {
        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            // Icon with gradient background
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: page.gradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 140, height: 140)
                    .shadow(color: page.gradient[0].opacity(0.5), radius: 30, x: 0, y: 10)

                Image(systemName: page.icon)
                    .font(.system(size: 56, weight: .medium))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 16) {
                Text(page.title)
                    .font(AppFonts.title)
                    .foregroundStyle(AppColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
