//
//  RouteViewModel.swift
//  Travel Planner
//

import Foundation
import MapKit
import SwiftUI

@Observable
class RouteViewModel {
    var route: MKRoute?
    var isLoading = false
    var error: Error?
    var estimatedTravelTime: TimeInterval?
    var distance: CLLocationDistance?

    func calculateRoute(
        from source: CLLocationCoordinate2D,
        to destination: CLLocationCoordinate2D,
        transportType: MKDirectionsTransportType = .automobile,
        avoidTraffic: Bool = true
    ) async {
        isLoading = true
        error = nil

        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: source))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: destination))
        request.transportType = transportType
        request.requestsAlternateRoutes = true

        let directions = MKDirections(request: request)

        do {
            let response = try await directions.calculate()

            // Select the best route (shortest time considering traffic if enabled)
            if avoidTraffic, let bestRoute = response.routes.min(by: { $0.expectedTravelTime < $1.expectedTravelTime }) {
                self.route = bestRoute
                self.estimatedTravelTime = bestRoute.expectedTravelTime
                self.distance = bestRoute.distance
            } else if let firstRoute = response.routes.first {
                self.route = firstRoute
                self.estimatedTravelTime = firstRoute.expectedTravelTime
                self.distance = firstRoute.distance
            }
        } catch {
            self.error = error
        }

        isLoading = false
    }

    func calculateRoute(to destinationName: String, from userLocation: CLLocationCoordinate2D) async {
        isLoading = true
        error = nil

        // First, geocode the destination
        let searchRequest = MKLocalSearch.Request()
        searchRequest.naturalLanguageQuery = destinationName
        searchRequest.region = MKCoordinateRegion(
            center: userLocation,
            latitudinalMeters: 1000000,
            longitudinalMeters: 1000000
        )

        let search = MKLocalSearch(request: searchRequest)

        do {
            let response = try await search.start()
            if let destinationItem = response.mapItems.first {
                await calculateRoute(
                    from: userLocation,
                    to: destinationItem.placemark.coordinate
                )
            }
        } catch {
            self.error = error
            isLoading = false
        }
    }

    var formattedTravelTime: String? {
        guard let time = estimatedTravelTime else { return nil }

        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.allowedUnits = [.hour, .minute]
        return formatter.string(from: time)
    }

    var formattedDistance: String? {
        guard let dist = distance else { return nil }

        let formatter = MKDistanceFormatter()
        formatter.unitStyle = .abbreviated
        return formatter.string(fromDistance: dist)
    }
}
