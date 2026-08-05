//
//  ItineraryRepositoryImpl.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Coordinates the itinerary store. Everything here is offline: itineraries are
/// built entirely from locally saved places with no network involvement.
@MainActor
final class ItineraryRepositoryImpl: ItineraryRepository {
    private let store: ItineraryStore
    private let observer: PersistenceObserver
    private let clock: DateProvider
    private let makeID: @Sendable () -> String

    init(
        store: ItineraryStore,
        observer: PersistenceObserver,
        clock: DateProvider,
        makeID: @escaping @Sendable () -> String = { UUID().uuidString }
    ) {
        self.store = store
        self.observer = observer
        self.clock = clock
        self.makeID = makeID
    }

    func observeItineraries() -> AsyncStream<[Itinerary]> {
        makeObservedStream(observer: observer) { [store] in
            let entities = (try? store.fetchAll()) ?? []
            return entities.map(ItineraryMapper.toDomain)
        }
    }

    func observeItineraries(cityId: String) -> AsyncStream<[Itinerary]> {
        makeObservedStream(observer: observer) { [store] in
            let entities = (try? store.fetchAll()) ?? []
            return entities.filter { $0.cityId == cityId }.map(ItineraryMapper.toDomain)
        }
    }

    @discardableResult
    func createItinerary(title: String, cityId: String) throws -> String {
        let id = makeID()
        try store.create(id: id, title: title, cityId: cityId, now: clock.now)
        return id
    }

    func addPlace(itineraryId: String, place: Place) throws {
        try store.addPlace(itineraryId: itineraryId, stopId: makeID(), placeId: place.id, name: place.name)
    }

    func removeStop(stopId: String) throws {
        try store.removePlace(stopId: stopId)
    }

    func setVisited(stopId: String, isVisited: Bool) throws {
        try store.setVisited(stopId: stopId, isVisited: isVisited)
    }

    func reorder(itineraryId: String, orderedStopIds: [String]) throws {
        try store.reorder(itineraryId: itineraryId, orderedStopIds: orderedStopIds)
    }

    func deleteItinerary(id: String) throws {
        try store.delete(id: id)
    }
}
