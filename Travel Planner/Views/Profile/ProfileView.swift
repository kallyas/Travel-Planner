//
//  ProfileView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var trips: [Trip]
    @AppStorage("defaultCurrency") private var defaultCurrency = Currency.usd.rawValue
    @AppStorage("enableNotifications") private var enableNotifications = true
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true

    @State private var showingCurrencyPicker = false
    @State private var showingAbout = false
    @State private var showingResetConfirmation = false

    private let notificationService = NotificationService.shared

    // Stats
    private var totalTrips: Int { trips.count }
    private var upcomingTrips: Int { trips.filter { $0.isUpcoming }.count }
    private var totalSpent: Double {
        trips.compactMap { $0.budget?.spent }.reduce(0, +)
    }
    private var countriesVisited: Int {
        Set(trips.filter { $0.isPast }.map { $0.destination }).count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Profile header
                        profileHeader

                        // Stats
                        statsSection

                        // Settings
                        settingsSection

                        // About
                        aboutSection

                        // Danger zone
                        dangerSection

                        Spacer(minLength: 100)
                    }
                    .padding()
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppColors.backgroundPrimary, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showingCurrencyPicker) {
                CurrencyPickerView(selectedCurrency: Binding(
                    get: { Currency(rawValue: defaultCurrency) ?? .usd },
                    set: { defaultCurrency = $0.rawValue }
                ))
            }
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
            .confirmationDialog(
                "Reset App",
                isPresented: $showingResetConfirmation
            ) {
                Button("Reset Everything", role: .destructive) {
                    resetApp()
                }
            } message: {
                Text("This will delete all trips, budgets, and settings. This action cannot be undone.")
            }
        }
    }

    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(AppColors.primaryBlue)
                    .frame(width: 80, height: 80)

                Image(systemName: "person.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 4) {
                Text("Traveler")
                    .font(AppFonts.title2)
                    .foregroundStyle(AppColors.textPrimary)

                Text("Planning adventures since 2026")
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Stats")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatCard(title: "Total Trips", value: "\(totalTrips)", icon: "airplane", color: AppColors.primaryBlue)
                StatCard(title: "Upcoming", value: "\(upcomingTrips)", icon: "calendar", color: AppColors.accentCyan)
                StatCard(title: "Total Spent", value: Currency.usd.format(totalSpent), icon: "creditcard", color: AppColors.warning)
                StatCard(title: "Destinations", value: "\(countriesVisited)", icon: "globe", color: AppColors.success)
            }
        }
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Settings")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: 0) {
                // Default currency
                SettingsRow(
                    icon: "dollarsign.circle",
                    title: "Default Currency",
                    value: Currency(rawValue: defaultCurrency)?.name ?? "USD",
                    showChevron: true
                ) {
                    showingCurrencyPicker = true
                }

                Divider()
                    .background(AppColors.backgroundSecondary)

                // Notifications
                HStack {
                    Image(systemName: "bell.badge")
                        .foregroundStyle(AppColors.primaryBlue)
                        .frame(width: 24)

                    Text("Notifications")
                        .font(AppFonts.subheadline)
                        .foregroundStyle(AppColors.textPrimary)

                    Spacer()

                    Toggle("", isOn: $enableNotifications)
                        .labelsHidden()
                        .tint(AppColors.primaryBlue)
                        .onChange(of: enableNotifications) { _, newValue in
                            if newValue {
                                Task {
                                    await notificationService.requestAuthorization()
                                }
                            }
                        }
                }
                .padding(16)
            }
            .background(AppColors.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: 0) {
                SettingsRow(
                    icon: "info.circle",
                    title: "About Travel Planner",
                    showChevron: true
                ) {
                    showingAbout = true
                }

                Divider()
                    .background(AppColors.backgroundSecondary)

                SettingsRow(
                    icon: "star",
                    title: "Rate App",
                    showChevron: true
                ) {
                    // Open App Store review
                }

                Divider()
                    .background(AppColors.backgroundSecondary)

                SettingsRow(
                    icon: "envelope",
                    title: "Send Feedback",
                    showChevron: true
                ) {
                    // Open email
                }
            }
            .background(AppColors.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private var dangerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Data")
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: 0) {
                SettingsRow(
                    icon: "arrow.clockwise",
                    title: "Replay Onboarding",
                    iconColor: AppColors.warning,
                    showChevron: true
                ) {
                    hasCompletedOnboarding = false
                }

                Divider()
                    .background(AppColors.backgroundSecondary)

                SettingsRow(
                    icon: "trash",
                    title: "Reset App",
                    iconColor: AppColors.error,
                    showChevron: true
                ) {
                    showingResetConfirmation = true
                }
            }
            .background(AppColors.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private func resetApp() {
        // Delete all trips
        for trip in trips {
            modelContext.delete(trip)
        }

        // Reset settings
        defaultCurrency = Currency.usd.rawValue
        enableNotifications = true
        hasCompletedOnboarding = false
    }
}

// MARK: - Supporting Views
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(AppFonts.title3)
                    .foregroundStyle(AppColors.textPrimary)

                Text(title)
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    var value: String? = nil
    var iconColor: Color = AppColors.primaryBlue
    var showChevron: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(iconColor)
                    .frame(width: 24)

                Text(title)
                    .font(AppFonts.subheadline)
                    .foregroundStyle(AppColors.textPrimary)

                Spacer()

                if let value = value {
                    Text(value)
                        .font(AppFonts.subheadline)
                        .foregroundStyle(AppColors.textSecondary)
                }

                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
            .padding(16)
        }
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                ScrollView {
                    VStack(spacing: 32) {
                        // Logo
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(AppColors.primaryBlue)
                                    .frame(width: 100, height: 100)

                                Image(systemName: "airplane.circle.fill")
                                    .font(.system(size: 48))
                                    .foregroundStyle(.white)
                            }

                            VStack(spacing: 4) {
                                Text("Travel Planner")
                                    .font(AppFonts.title)
                                    .foregroundStyle(AppColors.textPrimary)

                                Text("Version 1.0.0")
                                    .font(AppFonts.caption)
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                        }
                        .padding(.top, 32)

                        // Description
                        VStack(spacing: 12) {
                            Text("Your perfect travel companion")
                                .font(AppFonts.headline)
                                .foregroundStyle(AppColors.textPrimary)

                            Text("Plan trips, track budgets, navigate with ease, and never miss important reminders. Designed with a Revolut-inspired interface for a delightful experience.")
                                .font(AppFonts.body)
                                .foregroundStyle(AppColors.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.horizontal, 32)

                        // Features
                        VStack(spacing: 16) {
                            FeatureRow(icon: "airplane", title: "Trip Planning", description: "Organize your itineraries")
                            FeatureRow(icon: "creditcard", title: "Budget Tracking", description: "Track expenses by category")
                            FeatureRow(icon: "map", title: "Smart Navigation", description: "Routes avoiding traffic")
                            FeatureRow(icon: "bell", title: "Reminders", description: "Never miss important tasks")
                            FeatureRow(icon: "icloud", title: "CloudKit Sync", description: "Sync across all devices")
                        }
                        .padding(.horizontal)

                        Spacer(minLength: 50)
                    }
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(AppColors.primaryBlue.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .foregroundStyle(AppColors.primaryBlue)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFonts.subheadline)
                    .foregroundStyle(AppColors.textPrimary)

                Text(description)
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }

            Spacer()
        }
        .padding(12)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: Trip.self, inMemory: true)
}
