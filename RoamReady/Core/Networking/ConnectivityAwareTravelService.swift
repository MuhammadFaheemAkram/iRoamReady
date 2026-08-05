//
//  ConnectivityAwareTravelService.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Decorates a `TravelService` so that requests fail with `AppError.offline`
/// whenever the `NetworkMonitor` reports no connectivity.
///
/// This makes the demo's offline toggle *coherent*: flipping to offline both
/// shows the banner and causes syncs/refreshes to fail gracefully — which in
/// turn exercises the offline-first guarantee that a failed refresh leaves
/// cached data untouched. A real `URLSession` client would surface the same
/// error naturally; here we model it explicitly on top of the fake.
nonisolated final class ConnectivityAwareTravelService: TravelService {
    private let wrapped: TravelService
    private let monitor: NetworkMonitor

    init(wrapping wrapped: TravelService, monitor: NetworkMonitor) {
        self.wrapped = wrapped
        self.monitor = monitor
    }

    func cities() async throws -> [CityDTO] {
        try ensureOnline()
        return try await wrapped.cities()
    }

    func cityDetails(id: String) async throws -> CityDTO {
        try ensureOnline()
        return try await wrapped.cityDetails(id: id)
    }

    func places(cityId: String) async throws -> [PlaceDTO] {
        try ensureOnline()
        return try await wrapped.places(cityId: cityId)
    }

    private func ensureOnline() throws {
        guard monitor.isCurrentlyOnline else { throw AppError.offline }
    }
}
