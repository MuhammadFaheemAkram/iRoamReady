//
//  SavedPlaceUseCases.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Observe all saved places (fully offline — reads straight from SwiftData).
struct ObserveSavedPlacesUseCase {
    let repository: SavedPlaceRepository
    func callAsFunction() -> AsyncStream<[Place]> { repository.observeSavedPlaces() }
}

/// Remove a place from the saved set.
struct RemoveSavedPlaceUseCase {
    let repository: SavedPlaceRepository
    func callAsFunction(placeId: String) throws { try repository.removeSaved(placeId: placeId) }
}

/// Groups saved places by their city for the grouped Saved screen. Pure and
/// `nonisolated`.
nonisolated struct GroupSavedPlacesUseCase {
    func callAsFunction(_ places: [Place]) -> [SavedCityGroup] {
        let grouped = Dictionary(grouping: places, by: { $0.cityName })
        return grouped
            .map { SavedCityGroup(cityName: $0.key, places: $0.value.sorted { $0.name < $1.name }) }
            .sorted { $0.cityName < $1.cityName }
    }
}

/// A city's worth of saved places, used to render the grouped Saved list.
nonisolated struct SavedCityGroup: Identifiable, Equatable, Sendable {
    var id: String { cityName }
    let cityName: String
    let places: [Place]
}
