//
//  CityUseCases.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Use cases are thin, single-purpose seams between view models and
/// repositories. They keep view models free of repository wiring, give each
/// operation a name that reads like the feature, and make intent easy to test.

/// Observe all cached cities from the local store.
struct ObserveCitiesUseCase {
    let repository: CityRepository
    func callAsFunction() -> AsyncStream<[City]> { repository.observeCities() }
}

/// Observe a single cached city by id.
struct ObserveCityDetailUseCase {
    let repository: CityRepository
    func callAsFunction(id: String) -> AsyncStream<City?> { repository.observeCity(id: id) }
}

/// Refresh the full city list from the remote service into the store.
struct RefreshCitiesUseCase {
    let repository: CityRepository
    func callAsFunction() async throws { try await repository.refreshCities() }
}

/// Refresh a single city and its places (used by City Detail).
struct RefreshCityDetailUseCase {
    let cityRepository: CityRepository
    let placeRepository: PlaceRepository
    func callAsFunction(id: String) async throws {
        try await cityRepository.refreshCity(id: id)
        try await placeRepository.refreshPlaces(cityId: id)
    }
}

/// Filter cities by a free-text query over name and country. Pure and
/// `nonisolated` so it's trivially unit-testable without an actor hop.
nonisolated struct SearchCitiesUseCase {
    func callAsFunction(_ cities: [City], query: String) -> [City] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return cities }
        return cities.filter {
            $0.name.lowercased().contains(trimmed) || $0.country.lowercased().contains(trimmed)
        }
    }
}
