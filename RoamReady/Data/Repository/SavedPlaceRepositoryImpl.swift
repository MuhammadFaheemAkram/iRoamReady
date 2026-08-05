//
//  SavedPlaceRepositoryImpl.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Observes and mutates the saved-places set. Reads come straight from SwiftData,
/// so the Saved tab works with no network at all.
@MainActor
final class SavedPlaceRepositoryImpl: SavedPlaceRepository {
    private let store: PlaceStore
    private let observer: PersistenceObserver

    init(store: PlaceStore, observer: PersistenceObserver) {
        self.store = store
        self.observer = observer
    }

    func observeSavedPlaces() -> AsyncStream<[Place]> {
        makeObservedStream(observer: observer) { [store] in
            let entities = (try? store.fetchSaved()) ?? []
            return entities.map(PlaceMapper.toDomain)
        }
    }

    func removeSaved(placeId: String) throws {
        try store.setSaved(id: placeId, isSaved: false)
    }
}
