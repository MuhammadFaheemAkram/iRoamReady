//
//  PlaceUseCases.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Observe cached places for a city. Used by City Detail's popular-places
/// preview in Phase 3 and by the full Places screen in Phase 4.
struct ObservePlacesUseCase {
    let repository: PlaceRepository
    func callAsFunction(cityId: String) -> AsyncStream<[Place]> { repository.observePlaces(cityId: cityId) }
}

/// Refresh a city's places from the remote service into the store.
struct RefreshPlacesUseCase {
    let repository: PlaceRepository
    func callAsFunction(cityId: String) async throws { try await repository.refreshPlaces(cityId: cityId) }
}
