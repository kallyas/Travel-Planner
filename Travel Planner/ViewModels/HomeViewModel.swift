//
//  HomeViewModel.swift
//  Travel Planner
//

import Foundation
import SwiftData
import SwiftUI

@Observable
class HomeViewModel {
    var showingAddTrip = false
    var selectedTrip: Trip?

    func upcomingTrips(from trips: [Trip], limit: Int = 3) -> [Trip] {
        trips.filter { $0.isUpcoming || $0.isOngoing }
            .sorted { $0.startDate < $1.startDate }
            .prefix(limit)
            .map { $0 }
    }

    func tripsThisYear(from trips: [Trip]) -> Int {
        let currentYear = Calendar.current.component(.year, from: Date())
        return trips.filter {
            Calendar.current.component(.year, from: $0.startDate) == currentYear
        }.count
    }

    func uniqueDestinations(from trips: [Trip]) -> Int {
        Set(trips.map { $0.destination }).count
    }

    func totalBudgetRemaining(from trips: [Trip]) -> Double {
        trips.compactMap { $0.budget?.remaining }.reduce(0, +)
    }

    func primaryBudget(from trips: [Trip]) -> Budget? {
        upcomingTrips(from: trips, limit: 1).first?.budget
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }
}
