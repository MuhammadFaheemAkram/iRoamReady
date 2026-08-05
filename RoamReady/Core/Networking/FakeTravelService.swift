//
//  FakeTravelService.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// A `TravelService` backed by bundled JSON, a simulated network delay, and
/// optional error/offline toggles.
///
/// Marked `nonisolated` so it lives off the main actor (its JSON decoding and
/// `Task.sleep` run without touching UI isolation). All configuration is captured
/// as immutable, `Sendable` values, so the type is safely `Sendable` too.
///
/// The structure mirrors a real client on purpose: swapping in a `URLSession`
/// implementation would require no changes to the repositories that call it.
nonisolated final class FakeTravelService: TravelService {
    /// Tunable behaviour for the demo. `shouldThrowError` and `simulateOffline`
    /// default to `false`; the Sync Center / Settings demo flips connectivity via
    /// the `NetworkMonitor`, while these let tests force failures directly.
    struct Configuration: Sendable {
        var artificialDelay: Duration
        var shouldThrowError: Bool
        var simulateOffline: Bool

        init(
            artificialDelay: Duration = .milliseconds(600),
            shouldThrowError: Bool = false,
            simulateOffline: Bool = false
        ) {
            self.artificialDelay = artificialDelay
            self.shouldThrowError = shouldThrowError
            self.simulateOffline = simulateOffline
        }
    }

    private let configuration: Configuration
    /// Optional override bundle; defaults to `.main` so the JSON resources ship
    /// with the app (and are visible to hosted unit tests).
    private let resourceBundle: Bundle

    init(configuration: Configuration = .init(), bundle: Bundle = .main) {
        self.configuration = configuration
        self.resourceBundle = bundle
    }

    func cities() async throws -> [CityDTO] {
        try await simulateNetwork()
        return try decode([CityDTO].self, from: "cities")
    }

    func cityDetails(id: String) async throws -> CityDTO {
        try await simulateNetwork()
        let all = try decode([CityDTO].self, from: "cities")
        guard let match = all.first(where: { $0.id == id }) else { throw AppError.notFound }
        return match
    }

    func places(cityId: String) async throws -> [PlaceDTO] {
        try await simulateNetwork()
        let all = try decode([PlaceDTO].self, from: "places")
        return all.filter { $0.cityId == cityId }
    }

    // MARK: - Simulation

    private func simulateNetwork() async throws {
        try await Task.sleep(for: configuration.artificialDelay)
        if configuration.simulateOffline { throw AppError.offline }
        if configuration.shouldThrowError { throw AppError.server("Simulated failure") }
    }

    private func decode<T: Decodable>(_ type: T.Type, from resource: String) throws -> T {
        guard let url = resourceBundle.url(forResource: resource, withExtension: "json") else {
            throw AppError.server("Missing bundled resource: \(resource).json")
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(T.self, from: data)
        } catch is DecodingError {
            throw AppError.decoding
        } catch {
            throw AppError.server(error.localizedDescription)
        }
    }
}
