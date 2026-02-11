//
//  TripCard.swift
//  Travel Planner
//

import SwiftUI

struct TripCard: View {
    let trip: Trip
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button(action: { onTap?() }) {
            HStack(spacing: 12) {
                // Icon
                Circle()
                    .fill(AppColors.primaryBlue)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: tripIcon)
                            .font(.system(size: 18))
                            .foregroundStyle(.white)
                    )

                // Info
                VStack(alignment: .leading, spacing: 3) {
                    Text(trip.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                        .lineLimit(1)

                    Text(trip.destination)
                        .font(.system(size: 13))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(1)

                    Text(trip.formattedDateRange)
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.textTertiary)
                }

                Spacer()

                // Right side
                VStack(alignment: .trailing, spacing: 4) {
                    statusBadge

                    if let days = trip.daysUntilTrip {
                        Text("\(days)d")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AppColors.accentCyan)
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(14)
            .background(AppColors.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(ScaleButtonStyle())
    }

    @ViewBuilder
    private var statusBadge: some View {
        if trip.isOngoing {
            BadgeView(text: "Active", color: AppColors.success)
        } else if trip.isUpcoming {
            BadgeView(text: "Upcoming", color: AppColors.primaryBlue)
        } else {
            BadgeView(text: "Done", color: AppColors.textSecondary)
        }
    }

    private var tripIcon: String {
        let dest = trip.destination.lowercased()
        if dest.contains("beach") || dest.contains("island") { return "sun.max.fill" }
        if dest.contains("mountain") { return "mountain.2.fill" }
        if dest.contains("city") { return "building.2.fill" }
        return "airplane"
    }
}

struct BadgeView: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

#Preview {
    ZStack {
        AppColors.backgroundPrimary.ignoresSafeArea()
        VStack(spacing: 12) {
            TripCard(trip: Trip(
                name: "Safari Adventure",
                destination: "Murchison Falls, Uganda",
                startDate: Date().addingTimeInterval(86400 * 7),
                endDate: Date().addingTimeInterval(86400 * 14)
            ))
        }
        .padding()
    }
}
