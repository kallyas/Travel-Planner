//
//  MapView.swift
//  Travel Planner
//

import SwiftUI
import MapKit

struct MapView: View {
    let destination: String

    @State private var viewModel = RouteViewModel()
    @State private var locationService = LocationService()
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var destinationCoordinate: CLLocationCoordinate2D?
    @State private var isSearching = false
    @State private var searchError: String?
    @State private var showFullRoute = false

    var body: some View {
        ZStack {
            Map(position: $cameraPosition) {
                UserAnnotation()

                if let dest = destinationCoordinate {
                    Annotation(destination, coordinate: dest) {
                        DestinationMarker()
                    }
                }

                if let route = viewModel.route {
                    MapPolyline(route.polyline)
                        .stroke(AppColors.primaryBlue, lineWidth: 5)
                }
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .mapStyle(.standard(elevation: .realistic))

            // Overlays
            VStack(spacing: 0) {
                Spacer()

                if isSearching {
                    searchingPill
                } else if let error = searchError {
                    errorPill(error)
                } else if viewModel.route != nil {
                    routeCard
                } else if destinationCoordinate != nil {
                    destinationCard
                }
            }
            .padding()
        }
        .task {
            locationService.requestLocationPermission()
            await searchDestination()
        }
    }

    private var searchingPill: some View {
        HStack(spacing: 8) {
            ProgressView()
                .scaleEffect(0.8)
            Text("Finding \(destination)...")
                .font(.system(size: 14))
                .foregroundStyle(AppColors.textPrimary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
    }

    private func errorPill(_ message: String) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(AppColors.warning)
                Text(message)
                    .font(.system(size: 13))
                    .foregroundStyle(AppColors.textPrimary)
            }

            Button("Retry") {
                Task { await searchDestination() }
            }
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(AppColors.primaryBlue)
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var destinationCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(destination)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)

                Text("Destination found")
                    .font(.system(size: 12))
                    .foregroundStyle(AppColors.textSecondary)
            }

            Spacer()

            Button(action: openInMaps) {
                Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(AppColors.primaryBlue)
            }
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var routeCard: some View {
        VStack(spacing: 12) {
            // Route info
            HStack(spacing: 16) {
                // Time
                VStack(spacing: 2) {
                    Text(viewModel.formattedTravelTime ?? "--")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("drive")
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.textSecondary)
                }

                Divider()
                    .frame(height: 36)

                // Distance
                VStack(spacing: 2) {
                    Text(viewModel.formattedDistance ?? "--")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("away")
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.textSecondary)
                }

                Spacer()

                // Navigate button
                Button(action: openInMaps) {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                        Text("Go")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(AppColors.primaryBlue)
                    .clipShape(Capsule())
                }
            }

            // Destination
            HStack(spacing: 8) {
                Image(systemName: "mappin.circle.fill")
                    .foregroundStyle(AppColors.error)
                Text(destination)
                    .font(.system(size: 13))
                    .foregroundStyle(AppColors.textSecondary)
                    .lineLimit(1)
                Spacer()

                // Traffic indicator
                HStack(spacing: 4) {
                    Circle()
                        .fill(AppColors.success)
                        .frame(width: 6, height: 6)
                    Text("Low traffic")
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
        }
        .padding(16)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func searchDestination() async {
        guard !destination.isEmpty else { return }

        isSearching = true
        searchError = nil

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = destination

        let search = MKLocalSearch(request: request)

        do {
            let response = try await search.start()
            if let firstItem = response.mapItems.first {
                destinationCoordinate = firstItem.placemark.coordinate

                withAnimation {
                    cameraPosition = .camera(
                        MapCamera(centerCoordinate: firstItem.placemark.coordinate, distance: 50000)
                    )
                }

                if let userLoc = locationService.userLocation {
                    await viewModel.calculateRoute(from: userLoc, to: firstItem.placemark.coordinate)
                }
            } else {
                searchError = "Could not find location"
            }
        } catch let error as NSError {
            if error.code == NSURLErrorTimedOut || error.code == -1001 {
                searchError = "Connection timed out"
            } else {
                searchError = "Search failed"
            }
        }

        isSearching = false
    }

    private func openInMaps() {
        guard let dest = destinationCoordinate else { return }
        let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: dest))
        mapItem.name = destination
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
        ])
    }
}

struct DestinationMarker: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(AppColors.error)
                .frame(width: 28, height: 28)
                .shadow(color: AppColors.error.opacity(0.4), radius: 6, y: 3)

            Image(systemName: "mappin")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

// Map Explore View
struct MapExploreView: View {
    @State private var searchText = ""
    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var selectedResult: MKMapItem?
    @State private var searchResults: [MKMapItem] = []
    @State private var isSearching = false
    @State private var searchError: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Map(position: $cameraPosition, selection: $selectedResult) {
                    UserAnnotation()

                    ForEach(searchResults, id: \.self) { result in
                        Marker(result.name ?? "Location", coordinate: result.placemark.coordinate)
                            .tint(AppColors.primaryBlue)
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                }
                .mapStyle(.standard)

                VStack {
                    // Search bar
                    searchBar
                        .padding()

                    if let error = searchError {
                        errorBanner(error)
                            .padding(.horizontal)
                    }

                    Spacer()

                    if let selected = selectedResult {
                        placeCard(selected)
                            .padding()
                    }
                }
            }
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColors.textTertiary)

            TextField("Search places", text: $searchText)
                .font(.system(size: 15))
                .onSubmit { Task { await search() } }

            if isSearching {
                ProgressView()
                    .scaleEffect(0.7)
            } else if !searchText.isEmpty {
                Button {
                    searchText = ""
                    searchResults = []
                    searchError = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(AppColors.warning)
            Text(message)
                .font(.system(size: 12))
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func placeCard(_ item: MKMapItem) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name ?? "Unknown")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)

                if let address = item.placemark.title {
                    Text(address)
                        .font(.system(size: 12))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Button { item.openInMaps() } label: {
                Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(AppColors.primaryBlue)
            }
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func search() async {
        guard !searchText.isEmpty else { return }

        isSearching = true
        searchError = nil

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText
        let search = MKLocalSearch(request: request)

        do {
            let response = try await search.start()
            searchResults = response.mapItems

            if let first = response.mapItems.first {
                withAnimation {
                    cameraPosition = .camera(
                        MapCamera(centerCoordinate: first.placemark.coordinate, distance: 10000)
                    )
                }
            }
        } catch let error as NSError {
            if error.code == NSURLErrorTimedOut || error.code == -1001 {
                searchError = "Connection timed out"
            } else {
                searchError = "Search failed"
            }
        }

        isSearching = false
    }
}

#Preview {
    MapView(destination: "Kampala, Uganda")
}
