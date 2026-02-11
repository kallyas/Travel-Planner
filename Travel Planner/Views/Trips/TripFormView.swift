//
//  TripFormView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData

struct TripFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let mode: FormMode
    var existingTrip: Trip?

    @State private var name = ""
    @State private var destination = ""
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(86400 * 7)
    @State private var notes = ""
    @State private var budgetTotal: Double = 0
    @State private var selectedCurrency: Currency = .usd
    @State private var showingCurrencyPicker = false

    enum FormMode {
        case create
        case edit
    }

    init(mode: FormMode, trip: Trip? = nil) {
        self.mode = mode
        self.existingTrip = trip

        if let trip = trip {
            _name = State(initialValue: trip.name)
            _destination = State(initialValue: trip.destination)
            _startDate = State(initialValue: trip.startDate)
            _endDate = State(initialValue: trip.endDate)
            _notes = State(initialValue: trip.notes)
            if let budget = trip.budget {
                _budgetTotal = State(initialValue: budget.total)
                _selectedCurrency = State(initialValue: budget.currency)
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                ScrollView {
                    VStack(spacing: 24) {
                        // Trip Details Section
                        FormSection(title: "Trip Details") {
                            FormTextField(
                                label: "Trip Name",
                                placeholder: "Safari Adventure",
                                text: $name,
                                icon: "airplane"
                            )

                            FormTextField(
                                label: "Destination",
                                placeholder: "Murchison Falls, Uganda",
                                text: $destination,
                                icon: "mappin.and.ellipse"
                            )
                        }

                        // Dates Section
                        FormSection(title: "Dates") {
                            VStack(spacing: 16) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Start Date")
                                            .font(AppFonts.caption)
                                            .foregroundStyle(AppColors.textSecondary)

                                        DatePicker(
                                            "",
                                            selection: $startDate,
                                            displayedComponents: .date
                                        )
                                        .labelsHidden()
                                        .tint(AppColors.primaryBlue)
                                    }

                                    Spacer()

                                    Image(systemName: "arrow.right")
                                        .foregroundStyle(AppColors.textTertiary)

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text("End Date")
                                            .font(AppFonts.caption)
                                            .foregroundStyle(AppColors.textSecondary)

                                        DatePicker(
                                            "",
                                            selection: $endDate,
                                            in: startDate...,
                                            displayedComponents: .date
                                        )
                                        .labelsHidden()
                                        .tint(AppColors.primaryBlue)
                                    }
                                }

                                if tripDuration > 0 {
                                    HStack {
                                        Image(systemName: "calendar.badge.clock")
                                            .foregroundStyle(AppColors.accentCyan)
                                        Text("\(tripDuration) days")
                                            .font(AppFonts.subheadline)
                                            .foregroundStyle(AppColors.textSecondary)
                                    }
                                }
                            }
                        }

                        // Budget Section
                        FormSection(title: "Budget") {
                            VStack(spacing: 16) {
                                HStack {
                                    Button(action: { showingCurrencyPicker = true }) {
                                        HStack(spacing: 4) {
                                            Text(selectedCurrency.flag)
                                            Text(selectedCurrency.rawValue)
                                                .font(AppFonts.headline)
                                            Image(systemName: "chevron.down")
                                                .font(.caption)
                                        }
                                        .foregroundStyle(AppColors.textPrimary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(AppColors.backgroundSecondary)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }

                                    TextField("0", value: $budgetTotal, format: .number)
                                        .font(AppFonts.amountSmall)
                                        .foregroundStyle(AppColors.textPrimary)
                                        .keyboardType(.decimalPad)
                                        .multilineTextAlignment(.trailing)
                                }

                                if budgetTotal > 0 {
                                    HStack {
                                        Image(systemName: "info.circle")
                                            .foregroundStyle(AppColors.info)
                                        Text("Daily budget: \(selectedCurrency.format(budgetTotal / Double(max(tripDuration, 1))))")
                                            .font(AppFonts.caption)
                                            .foregroundStyle(AppColors.textSecondary)
                                    }
                                }
                            }
                        }

                        // Notes Section
                        FormSection(title: "Notes") {
                            TextEditor(text: $notes)
                                .frame(minHeight: 100)
                                .padding(12)
                                .background(AppColors.backgroundSecondary)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .font(AppFonts.body)
                                .scrollContentBackground(.hidden)
                        }

                        // Save Button
                        RevolutButton(
                            mode == .create ? "Create Trip" : "Save Changes",
                            icon: mode == .create ? "plus" : "checkmark",
                            style: .primary
                        ) {
                            saveTrip()
                        }
                        .disabled(!isFormValid)
                        .opacity(isFormValid ? 1 : 0.6)
                        .padding(.top)

                        Spacer(minLength: 50)
                    }
                    .padding()
                }
            }
            .navigationTitle(mode == .create ? "New Trip" : "Edit Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(AppColors.textSecondary)
                }
            }
            .sheet(isPresented: $showingCurrencyPicker) {
                CurrencyPickerView(selectedCurrency: $selectedCurrency)
            }
        }
    }

    private var tripDuration: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }

    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !destination.trimmingCharacters(in: .whitespaces).isEmpty &&
        endDate >= startDate
    }

    private func saveTrip() {
        if mode == .create {
            let trip = Trip(
                name: name.trimmingCharacters(in: .whitespaces),
                destination: destination.trimmingCharacters(in: .whitespaces),
                startDate: startDate,
                endDate: endDate,
                notes: notes
            )

            if budgetTotal > 0 {
                let budget = Budget(total: budgetTotal, currency: selectedCurrency)
                trip.budget = budget
            }

            modelContext.insert(trip)
        } else if let trip = existingTrip {
            trip.name = name.trimmingCharacters(in: .whitespaces)
            trip.destination = destination.trimmingCharacters(in: .whitespaces)
            trip.startDate = startDate
            trip.endDate = endDate
            trip.notes = notes

            if let budget = trip.budget {
                budget.total = budgetTotal
                budget.currency = selectedCurrency
            } else if budgetTotal > 0 {
                let budget = Budget(total: budgetTotal, currency: selectedCurrency)
                trip.budget = budget
            }
        }

        dismiss()
    }
}

// MARK: - Supporting Views
struct FormSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(AppFonts.headline)
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: 16) {
                content
            }
            .padding(16)
            .background(AppColors.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

struct FormTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.textSecondary)

            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundStyle(AppColors.textTertiary)
                }

                TextField(placeholder, text: $text)
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.textPrimary)
            }
            .padding(12)
            .background(AppColors.backgroundSecondary)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

struct CurrencyPickerView: View {
    @Binding var selectedCurrency: Currency
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                List {
                    ForEach(Currency.allCases) { currency in
                        Button {
                            selectedCurrency = currency
                            dismiss()
                        } label: {
                            HStack {
                                Text(currency.flag)
                                    .font(.title2)

                                VStack(alignment: .leading) {
                                    Text(currency.rawValue)
                                        .font(AppFonts.headline)
                                        .foregroundStyle(AppColors.textPrimary)

                                    Text(currency.name)
                                        .font(AppFonts.caption)
                                        .foregroundStyle(AppColors.textSecondary)
                                }

                                Spacer()

                                if currency == selectedCurrency {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(AppColors.primaryBlue)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .listRowBackground(AppColors.backgroundCard)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Select Currency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    TripFormView(mode: .create)
}
