//
//  NotificationService.swift
//  Travel Planner
//

import Foundation
import UserNotifications
import SwiftUI

@Observable
class NotificationService {
    static let shared = NotificationService()

    var isAuthorized = false
    var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private init() {
        Task {
            await checkAuthorizationStatus()
        }
    }

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )
            await MainActor.run {
                isAuthorized = granted
            }
            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
    }

    func checkAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        await MainActor.run {
            authorizationStatus = settings.authorizationStatus
            isAuthorized = settings.authorizationStatus == .authorized
        }
    }

    func scheduleReminder(_ reminder: Reminder) async {
        if !isAuthorized {
            let granted = await requestAuthorization()
            if !granted { return }
        }

        let content = UNMutableNotificationContent()
        content.title = "Travel Reminder"
        content.body = reminder.title
        content.sound = .default
        content.badge = 1

        if !reminder.notes.isEmpty {
            content.subtitle = reminder.notes
        }

        let triggerDate = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: reminder.dueDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)

        let request = UNNotificationRequest(
            identifier: reminder.notificationId ?? UUID().uuidString,
            content: content,
            trigger: trigger
        )

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            print("Failed to schedule notification: \(error)")
        }
    }

    func cancelReminder(_ reminder: Reminder) {
        guard let notificationId = reminder.notificationId else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [notificationId]
        )
    }

    func cancelAllReminders(for trip: Trip) {
        let identifiers = trip.reminders.compactMap { $0.notificationId }
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: identifiers
        )
    }

    func getPendingNotifications() async -> [UNNotificationRequest] {
        await UNUserNotificationCenter.current().pendingNotificationRequests()
    }

    // Schedule a trip reminder (before trip starts)
    func scheduleTripReminder(for trip: Trip, daysBefore: Int = 1) async {
        guard isAuthorized else { return }

        let content = UNMutableNotificationContent()
        content.title = "Upcoming Trip"
        content.body = "Your trip to \(trip.destination) starts in \(daysBefore) day\(daysBefore == 1 ? "" : "s")!"
        content.sound = .default

        guard let triggerDate = Calendar.current.date(byAdding: .day, value: -daysBefore, to: trip.startDate) else {
            return
        }

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "trip-\(trip.id.uuidString)",
            content: content,
            trigger: trigger
        )

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            print("Failed to schedule trip reminder: \(error)")
        }
    }
}
