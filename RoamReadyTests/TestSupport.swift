//
//  TestSupport.swift
//  RoamReadyTests
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation
import SwiftData
@testable import RoamReady

/// A deterministic `TravelService` for repository tests: returns fixed DTOs and
/// can be told to fail with a specific `AppError`.
nonisolated final class StubTravelService: TravelService {
    let citiesToReturn: [CityDTO]
    let placesToReturn: [PlaceDTO]
    let error: AppError?

    init(cities: [CityDTO] = [], places: [PlaceDTO] = [], error: AppError? = nil) {
        self.citiesToReturn = cities
        self.placesToReturn = places
        self.error = error
    }

    func cities() async throws -> [CityDTO] {
        if let error { throw error }
        return citiesToReturn
    }

    func cityDetails(id: String) async throws -> CityDTO {
        if let error { throw error }
        guard let match = citiesToReturn.first(where: { $0.id == id }) else { throw AppError.notFound }
        return match
    }

    func places(cityId: String) async throws -> [PlaceDTO] {
        if let error { throw error }
        return placesToReturn.filter { $0.cityId == cityId }
    }
}

/// Convenience factories for building test fixtures.
enum Fixtures {
    static func cityDTO(id: String, name: String = "City", country: String = "Country") -> CityDTO {
        CityDTO(id: id, name: name, country: country, description: "desc", imageURL: nil, travelTips: ["tip"])
    }

    static func placeDTO(id: String, cityId: String, name: String = "Place", category: String = "landmark", rating: Double = 4.5) -> PlaceDTO {
        PlaceDTO(id: id, cityId: cityId, name: name, description: "desc", category: category, imageURL: nil, rating: rating)
    }
}

/// Wires an in-memory SwiftData stack plus stores and repositories, so each test
/// runs against a fresh, isolated source of truth. Main-actor isolated because
/// the SwiftData context and stores are.
@MainActor
final class TestWorld {
    let container: ModelContainer
    let context: ModelContext
    let observer: PersistenceObserver
    let clock: MutableDateProvider

    let cityStore: CityStore
    let placeStore: PlaceStore
    let itineraryStore: ItineraryStore
    let metadataStore: SyncMetadataStore
    let settingsStore: SettingsStore

    let service: StubTravelService
    let networkMonitor: FakeNetworkMonitor

    let cityRepository: CityRepositoryImpl
    let placeRepository: PlaceRepositoryImpl
    let savedPlaceRepository: SavedPlaceRepositoryImpl
    let itineraryRepository: ItineraryRepositoryImpl
    let syncRepository: SyncRepositoryImpl
    let settingsRepository: SettingsRepositoryImpl

    init(
        cities: [CityDTO] = [],
        places: [PlaceDTO] = [],
        serviceError: AppError? = nil,
        now: Date = Date(timeIntervalSince1970: 1_000_000)
    ) {
        self.container = PersistenceController.makeContainer(inMemory: true)
        self.context = container.mainContext
        self.observer = PersistenceObserver()
        self.clock = MutableDateProvider(now: now)

        self.cityStore = CityStore(context: context, observer: observer)
        self.placeStore = PlaceStore(context: context, observer: observer)
        self.itineraryStore = ItineraryStore(context: context, observer: observer)
        self.metadataStore = SyncMetadataStore(context: context, observer: observer)
        // Unique suite per instance keeps settings tests isolated.
        self.settingsStore = SettingsStore(defaults: UserDefaults(suiteName: "test.\(UUID().uuidString)")!)

        self.service = StubTravelService(cities: cities, places: places, error: serviceError)
        self.networkMonitor = FakeNetworkMonitor()

        self.cityRepository = CityRepositoryImpl(
            store: cityStore, service: service, observer: observer, settings: settingsStore, clock: clock
        )
        self.placeRepository = PlaceRepositoryImpl(
            store: placeStore, cityStore: cityStore, service: service, observer: observer, clock: clock
        )
        self.savedPlaceRepository = SavedPlaceRepositoryImpl(store: placeStore, observer: observer)
        self.itineraryRepository = ItineraryRepositoryImpl(store: itineraryStore, observer: observer, clock: clock)
        self.settingsRepository = SettingsRepositoryImpl(store: settingsStore)
        self.syncRepository = SyncRepositoryImpl(
            cityStore: cityStore, placeStore: placeStore, itineraryStore: itineraryStore,
            metadataStore: metadataStore,
            cityRepository: cityRepository, placeRepository: placeRepository,
            networkMonitor: networkMonitor, settings: settingsStore, observer: observer, clock: clock
        )
    }
}

/// Returns the first value emitted by an `AsyncStream` (used to sample the
/// current snapshot of an observed stream).
func firstValue<T>(of stream: AsyncStream<T>) async -> T? {
    for await value in stream {
        return value
    }
    return nil
}

/// Polls `condition` on the main actor until it becomes true or the timeout
/// elapses. Used to await asynchronous view-model state without fixed sleeps.
@MainActor
func waitUntil(timeout: Duration = .seconds(2), _ condition: @MainActor () -> Bool) async {
    let clock = ContinuousClock()
    let deadline = clock.now.advanced(by: timeout)
    while !condition() {
        if clock.now >= deadline { return }
        try? await Task.sleep(for: .milliseconds(10))
    }
}
