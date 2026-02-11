//
//  TripsViewModel.swift
//  Travel Planner
//

import Foundation
import SwiftData
import SwiftUI

@Observable
class TripsViewModel {
    var searchText = ""
    var selectedFilter: TripFilter = .all
    var sortOrder: TripSortOrder = .startDate

    enum TripFilter: String, CaseIterable {
        case all = "All"
        case upcoming = "Upcoming"
        case ongoing = "Active"
        case past = "Past"
    }

    enum TripSortOrder: String, CaseIterable {
        case startDate = "Date"
        case name = "Name"
        case createdAt = "Created"
    }

    func filteredTrips(_ trips: [Trip]) -> [Trip] {
        var result = trips

        // Apply search filter
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.destination.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Apply status filter
        switch selectedFilter {
        case .all:
            break
        case .upcoming:
            result = result.filter { $0.isUpcoming }
        case .ongoing:
            result = result.filter { $0.isOngoing }
        case .past:
            result = result.filter { $0.isPast }
        }

        // Apply sorting
        switch sortOrder {
        case .startDate:
            result.sort { $0.startDate < $1.startDate }
        case .name:
            result.sort { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .createdAt:
            result.sort { $0.createdAt > $1.createdAt }
        }

        return result
    }

    func createTrip(
        name: String,
        destination: String,
        startDate: Date,
        endDate: Date,
        notes: String,
        budgetTotal: Double,
        currency: Currency,
        context: ModelContext
    ) {
        let trip = Trip(
            name: name,
            destination: destination,
            startDate: startDate,
            endDate: endDate,
            notes: notes
        )

        let budget = Budget(total: budgetTotal, currency: currency)
        trip.budget = budget

        context.insert(trip)

        do {
            try context.save()
        } catch {
            print("Failed to save trip: \(error)")
        }
    }

    func deleteTrip(_ trip: Trip, context: ModelContext) {
        context.delete(trip)

        do {
            try context.save()
        } catch {
            print("Failed to delete trip: \(error)")
        }
    }

    func updateTrip(
        _ trip: Trip,
        name: String,
        destination: String,
        startDate: Date,
        endDate: Date,
        notes: String,
        context: ModelContext
    ) {
        trip.name = name
        trip.destination = destination
        trip.startDate = startDate
        trip.endDate = endDate
        trip.notes = notes

        do {
            try context.save()
        } catch {
            print("Failed to update trip: \(error)")
        }
    }
}
