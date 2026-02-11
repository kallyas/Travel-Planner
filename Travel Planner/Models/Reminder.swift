//
//  Reminder.swift
//  Travel Planner
//

import Foundation
import SwiftData

@Model
final class Reminder {
    var id: UUID
    var title: String
    var notes: String
    var dueDate: Date
    var isCompleted: Bool
    var notificationEnabled: Bool
    var notificationId: String?

    var trip: Trip?

    init(
        id: UUID = UUID(),
        title: String = "",
        notes: String = "",
        dueDate: Date = Date(),
        isCompleted: Bool = false,
        notificationEnabled: Bool = true
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.notificationEnabled = notificationEnabled
        self.notificationId = UUID().uuidString
    }

    var isOverdue: Bool {
        !isCompleted && dueDate < Date()
    }

    var isPending: Bool {
        !isCompleted && dueDate >= Date()
    }

    var formattedDueDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: dueDate)
    }

    var relativeDueDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: dueDate, relativeTo: Date())
    }
}
