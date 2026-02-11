//
//  Trip.swift
//  Travel Planner
//

import Foundation
import SwiftData

@Model
final class Trip {
    var id: UUID
    var name: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var notes: String
    var coverImageName: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Budget.trip)
    var budget: Budget?

    @Relationship(deleteRule: .cascade, inverse: \ItineraryItem.trip)
    var itineraryItems: [ItineraryItem]

    @Relationship(deleteRule: .cascade, inverse: \Reminder.trip)
    var reminders: [Reminder]

    init(
        id: UUID = UUID(),
        name: String = "",
        destination: String = "",
        startDate: Date = Date(),
        endDate: Date = Date().addingTimeInterval(86400 * 7),
        notes: String = "",
        coverImageName: String = "trip_default",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.destination = destination
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
        self.coverImageName = coverImageName
        self.createdAt = createdAt
        self.itineraryItems = []
        self.reminders = []
    }

    var duration: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }

    var isUpcoming: Bool {
        startDate > Date()
    }

    var isOngoing: Bool {
        let now = Date()
        return startDate <= now && endDate >= now
    }

    var isPast: Bool {
        endDate < Date()
    }

    var daysUntilTrip: Int? {
        guard isUpcoming else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: startDate).day
    }

    var formattedDateRange: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium

        if Calendar.current.isDate(startDate, equalTo: endDate, toGranularity: .year) {
            let startFormatter = DateFormatter()
            startFormatter.dateFormat = "MMM d"
            let endFormatter = DateFormatter()
            endFormatter.dateFormat = "MMM d, yyyy"
            return "\(startFormatter.string(from: startDate)) - \(endFormatter.string(from: endDate))"
        }
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }
}
