//
//  PlaceRepositoryImpl.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Coordinates the place store with the travel service. Refresh preserves the
/// user-owned `isSaved` flag and denormalises the city name so saved places stay
/// usable offline.
@MainActor
final class PlaceRepositoryImpl: PlaceRepository {
    private let store: PlaceStore
    private let cityStore: CityStore
    private let service: TravelService
    private let observer: PersistenceObserver
    private let clock: DateProvider

    init(
        store: PlaceStore,
        cityStore: CityStore,
        service: TravelService,
        observer: PersistenceObserver,
        clock: DateProvider
    ) {
        self.store = store
        self.cityStore = cityStore
        self.service = service
        self.observer = observer
        self.clock = clock
    }

    func observePlaces(cityId: String) -> AsyncStream<[Place]> {
        makeObservedStream(observer: observer) { [store] in
            let entities = (try? store.fetch(cityId: cityId)) ?? []
            return entities.map(PlaceMapper.toDomain)
        }
    }

    func refreshPlaces(cityId: String) async throws {
        let dtos = try await service.places(cityId: cityId)
        // Link places to their city entity and carry its display name.
        let cityEntity = try cityStore.fetch(id: cityId)
        let cityName = cityEntity?.name ?? cityId
        try store.upsert(dtos, cityName: cityName, city: cityEntity, now: clock.now)
    }

    func setSaved(placeId: String, isSaved: Bool) throws {
        try store.setSaved(id: placeId, isSaved: isSaved)
    }
}
