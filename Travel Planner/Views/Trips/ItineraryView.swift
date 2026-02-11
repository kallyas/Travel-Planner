//
//  ItineraryView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData

struct AddItineraryItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let trip: Trip

    @State private var title = ""
    @State private var itemDescription = ""
    @State private var date: Date
    @State private var hasTime = false
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var location = ""
    @State private var notes = ""

    init(trip: Trip) {
        self.trip = trip
        _date = State(initialValue: trip.startDate)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                ScrollView {
                    VStack(spacing: 24) {
                        FormSection(title: "Activity Details") {
                            FormTextField(
                                label: "Title",
                                placeholder: "Visit National Park",
                                text: $title,
                                icon: "star"
                            )

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Description")
                                    .font(AppFonts.caption)
                                    .foregroundStyle(AppColors.textSecondary)

                                TextEditor(text: $itemDescription)
                                    .frame(minHeight: 80)
                                    .padding(12)
                                    .background(AppColors.backgroundSecondary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .font(AppFonts.body)
                                    .scrollContentBackground(.hidden)
                            }
                        }

                        FormSection(title: "Date & Time") {
                            VStack(spacing: 16) {
                                HStack {
                                    Text("Date")
                                        .font(AppFonts.subheadline)
                                        .foregroundStyle(AppColors.textPrimary)

                                    Spacer()

                                    DatePicker(
                                        "",
                                        selection: $date,
                                        in: trip.startDate...trip.endDate,
                                        displayedComponents: .date
                                    )
                                    .labelsHidden()
                                    .tint(AppColors.primaryBlue)
                                }

                                Toggle(isOn: $hasTime) {
                                    Text("Set Time")
                                        .font(AppFonts.subheadline)
                                        .foregroundStyle(AppColors.textPrimary)
                                }
                                .tint(AppColors.primaryBlue)

                                if hasTime {
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text("Start")
                                                .font(AppFonts.caption)
                                                .foregroundStyle(AppColors.textSecondary)

                                            DatePicker(
                                                "",
                                                selection: $startTime,
                                                displayedComponents: .hourAndMinute
                                            )
                                            .labelsHidden()
                                            .tint(AppColors.primaryBlue)
                                        }

                                        Spacer()

                                        VStack(alignment: .trailing) {
                                            Text("End")
                                                .font(AppFonts.caption)
                                                .foregroundStyle(AppColors.textSecondary)

                                            DatePicker(
                                                "",
                                                selection: $endTime,
                                                displayedComponents: .hourAndMinute
                                            )
                                            .labelsHidden()
                                            .tint(AppColors.primaryBlue)
                                        }
                                    }
                                }
                            }
                        }

                        FormSection(title: "Location") {
                            FormTextField(
                                label: "Location",
                                placeholder: "Enter location or address",
                                text: $location,
                                icon: "mappin.and.ellipse"
                            )
                        }

                        FormSection(title: "Notes") {
                            TextEditor(text: $notes)
                                .frame(minHeight: 80)
                                .padding(12)
                                .background(AppColors.backgroundSecondary)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .font(AppFonts.body)
                                .scrollContentBackground(.hidden)
                        }

                        RevolutButton("Add to Itinerary", icon: "plus", style: .primary) {
                            saveItem()
                        }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                        .opacity(title.trimmingCharacters(in: .whitespaces).isEmpty ? 0.6 : 1)

                        Spacer(minLength: 50)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
    }

    private func saveItem() {
        let item = ItineraryItem(
            title: title.trimmingCharacters(in: .whitespaces),
            itemDescription: itemDescription,
            date: date,
            startTime: hasTime ? startTime : nil,
            endTime: hasTime ? endTime : nil,
            location: location.trimmingCharacters(in: .whitespaces),
            notes: notes
        )

        trip.itineraryItems.append(item)
        dismiss()
    }
}

struct ItineraryDetailView: View {
    @Bindable var item: ItineraryItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Status toggle
                        HStack {
                            Text("Status")
                                .font(AppFonts.headline)
                                .foregroundStyle(AppColors.textPrimary)

                            Spacer()

                            Toggle("", isOn: $item.isCompleted)
                                .labelsHidden()
                                .tint(AppColors.success)
                        }
                        .padding()
                        .background(AppColors.backgroundCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        // Details
                        VStack(alignment: .leading, spacing: 16) {
                            if let timeRange = item.formattedTimeRange {
                                DetailRow(icon: "clock", title: "Time", value: timeRange)
                            }

                            DetailRow(
                                icon: "calendar",
                                title: "Date",
                                value: item.date.formatted(.dateTime.weekday(.wide).month().day())
                            )

                            if !item.location.isEmpty {
                                DetailRow(icon: "mappin", title: "Location", value: item.location)
                            }

                            if !item.itemDescription.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Description")
                                        .font(AppFonts.caption)
                                        .foregroundStyle(AppColors.textSecondary)

                                    Text(item.itemDescription)
                                        .font(AppFonts.body)
                                        .foregroundStyle(AppColors.textPrimary)
                                }
                            }

                            if !item.notes.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Notes")
                                        .font(AppFonts.caption)
                                        .foregroundStyle(AppColors.textSecondary)

                                    Text(item.notes)
                                        .font(AppFonts.body)
                                        .foregroundStyle(AppColors.textPrimary)
                                }
                            }
                        }
                        .padding()
                        .background(AppColors.backgroundCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding()
                }
            }
            .navigationTitle(item.title)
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

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(AppColors.primaryBlue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.textSecondary)

                Text(value)
                    .font(AppFonts.subheadline)
                    .foregroundStyle(AppColors.textPrimary)
            }
        }
    }
}

#Preview {
    AddItineraryItemView(trip: Trip(name: "Test Trip", destination: "Test"))
}
