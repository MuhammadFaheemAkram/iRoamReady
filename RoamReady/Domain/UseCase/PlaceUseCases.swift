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

/// Save a place for offline access.
struct SavePlaceUseCase {
    let repository: PlaceRepository
    func callAsFunction(placeId: String) throws { try repository.setSaved(placeId: placeId, isSaved: true) }
}

/// Remove a place from the saved (offline) set.
struct UnsavePlaceUseCase {
    let repository: PlaceRepository
    func callAsFunction(placeId: String) throws { try repository.setSaved(placeId: placeId, isSaved: false) }
}

/// Filter places by an optional category. `nil` means "all categories". Pure and
/// `nonisolated` for easy testing.
nonisolated struct FilterPlacesUseCase {
    func callAsFunction(_ places: [Place], category: PlaceCategory?) -> [Place] {
        guard let category else { return places }
        return places.filter { $0.category == category }
    }
}

/// Free-text search over a place's name, description, and category. Pure and
/// `nonisolated`.
nonisolated struct SearchPlacesUseCase {
    func callAsFunction(_ places: [Place], query: String) -> [Place] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return places }
        return places.filter {
            $0.name.lowercased().contains(trimmed)
                || $0.description.lowercased().contains(trimmed)
                || $0.category.title.lowercased().contains(trimmed)
        }
    }
}
