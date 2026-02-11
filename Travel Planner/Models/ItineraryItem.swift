//
//  ItineraryItem.swift
//  Travel Planner
//

import Foundation
import SwiftData

@Model
final class ItineraryItem {
    var id: UUID
    var title: String
    var itemDescription: String
    var date: Date
    var startTime: Date?
    var endTime: Date?
    var location: String
    var locationLatitude: Double?
    var locationLongitude: Double?
    var notes: String
    var isCompleted: Bool

    var trip: Trip?

    init(
        id: UUID = UUID(),
        title: String = "",
        itemDescription: String = "",
        date: Date = Date(),
        startTime: Date? = nil,
        endTime: Date? = nil,
        location: String = "",
        locationLatitude: Double? = nil,
        locationLongitude: Double? = nil,
        notes: String = "",
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.itemDescription = itemDescription
        self.date = date
        self.startTime = startTime
        self.endTime = endTime
        self.location = location
        self.locationLatitude = locationLatitude
        self.locationLongitude = locationLongitude
        self.notes = notes
        self.isCompleted = isCompleted
    }

    var formattedTimeRange: String? {
        guard let start = startTime else { return nil }
        let formatter = DateFormatter()
        formatter.timeStyle = .short

        if let end = endTime {
            return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
        }
        return formatter.string(from: start)
    }

    var hasLocation: Bool {
        locationLatitude != nil && locationLongitude != nil
    }
}
