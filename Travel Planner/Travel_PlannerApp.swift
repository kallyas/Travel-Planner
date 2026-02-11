//
//  Travel_PlannerApp.swift
//  Travel Planner
//
//  Created by Tumuhirwe Iden on 11/02/2026.
//

import SwiftUI
import SwiftData

@main
struct Travel_PlannerApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Trip.self,
            Budget.self,
            Expense.self,
            ItineraryItem.self,
            Reminder.self
        ])

        // Note: To enable CloudKit sync, configure CloudKit capability in Xcode first,
        // then change cloudKitDatabase to: .private("iCloud.com.yourteam.TravelPlanner")
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .none
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
