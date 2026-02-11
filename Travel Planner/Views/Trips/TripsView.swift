//
//  TripsView.swift
//  Travel Planner
//

import SwiftUI
import SwiftData

struct TripsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Trip.startDate) private var trips: [Trip]
    @State private var viewModel = TripsViewModel()
    @State private var showingAddTrip = false
    @State private var selectedTrip: Trip?
    @State private var tripToDelete: Trip?
    @State private var showingDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground(style: .subtle)

                if trips.isEmpty {
                    emptyStateView
                } else {
                    tripListView
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        FABButton(icon: "plus") {
                            showingAddTrip = true
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("My Trips")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppColors.backgroundPrimary, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .searchable(text: $viewModel.searchText, prompt: "Search trips")
            .sheet(isPresented: $showingAddTrip) {
                TripFormView(mode: .create)
            }
            .sheet(item: $selectedTrip) { trip in
                TripDetailView(trip: trip)
            }
            .confirmationDialog(
                "Delete Trip",
                isPresented: $showingDeleteConfirmation,
                presenting: tripToDelete
            ) { trip in
                Button("Delete", role: .destructive) {
                    viewModel.deleteTrip(trip, context: modelContext)
                }
            } message: { trip in
                Text("Are you sure you want to delete \"\(trip.name)\"? This action cannot be undone.")
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "airplane.circle")
                .font(.system(size: 80))
                .foregroundStyle(AppColors.textTertiary)

            VStack(spacing: 8) {
                Text("No Trips Yet")
                    .font(AppFonts.title2)
                    .foregroundStyle(AppColors.textPrimary)

                Text("Start planning your next adventure!")
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.textSecondary)
            }

            RevolutButton("Create First Trip", icon: "plus", style: .primary) {
                showingAddTrip = true
            }
            .padding(.horizontal, 48)
        }
    }

    private var tripListView: some View {
        VStack(spacing: 0) {
            // Filter tabs
            filterTabsView

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.filteredTrips(trips)) { trip in
                        TripCard(trip: trip) {
                            selectedTrip = trip
                        }
                        .contextMenu {
                            Button {
                                selectedTrip = trip
                            } label: {
                                Label("View Details", systemImage: "eye")
                            }

                            Button(role: .destructive) {
                                tripToDelete = trip
                                showingDeleteConfirmation = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding()
            }
        }
    }

    private var filterTabsView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TripsViewModel.TripFilter.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.rawValue,
                        isSelected: viewModel.selectedFilter == filter
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            viewModel.selectedFilter = filter
                        }
                    }
                }

                Divider()
                    .frame(height: 24)

                Menu {
                    ForEach(TripsViewModel.TripSortOrder.allCases, id: \.self) { order in
                        Button(order.rawValue) {
                            viewModel.sortOrder = order
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                        Text(viewModel.sortOrder.rawValue)
                    }
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(AppColors.backgroundCard)
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFonts.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundStyle(isSelected ? .white : AppColors.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? AppColors.primaryBlue : AppColors.backgroundCard)
                .clipShape(Capsule())
        }
    }
}

#Preview {
    TripsView()
        .modelContainer(for: Trip.self, inMemory: true)
}
