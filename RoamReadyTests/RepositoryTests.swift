//
//  RepositoryTests.swift
//  RoamReadyTests
//
//  Created by BitFuse on 05/08/2026.
//

import Testing
import Foundation
@testable import RoamReady

@Suite("Repositories (offline-first flow)")
@MainActor
struct RepositoryTests {

    @Test("refreshCities writes remote data into the store and observers see it")
    func refreshWritesToStore() async throws {
        let world = TestWorld(cities: [Fixtures.cityDTO(id: "paris", name: "Paris"), Fixtures.cityDTO(id: "rome", name: "Rome")])

        // Before refresh, the observed stream reflects an empty store.
        let before = await firstValue(of: world.cityRepository.observeCities())
        #expect(before?.isEmpty == true)

        try await world.cityRepository.refreshCities()

        let after = await firstValue(of: world.cityRepository.observeCities())
        #expect(after?.count == 2)
        #expect(after?.map(\.name).sorted() == ["Paris", "Rome"])
    }

    @Test("an already-open cities stream re-emits after a later refresh")
    func liveReemission() async throws {
        let world = TestWorld(cities: [Fixtures.cityDTO(id: "paris", name: "Paris")])
        var iterator = world.cityRepository.observeCities().makeAsyncIterator()

        let first = await iterator.next()
        #expect(first?.isEmpty == true)

        try await world.cityRepository.refreshCities()

        let second = await iterator.next()
        #expect(second?.count == 1)
    }

    @Test("refreshPlaces writes places for a city into the store")
    func refreshPlacesWritesToStore() async throws {
        let world = TestWorld(
            cities: [Fixtures.cityDTO(id: "paris", name: "Paris")],
            places: [Fixtures.placeDTO(id: "eiffel", cityId: "paris"), Fixtures.placeDTO(id: "louvre", cityId: "paris")]
        )
        try await world.cityRepository.refreshCities()
        try await world.placeRepository.refreshPlaces(cityId: "paris")

        let places = await firstValue(of: world.placeRepository.observePlaces(cityId: "paris"))
        #expect(places?.count == 2)
        #expect(places?.allSatisfy { $0.cityName == "Paris" } == true)
    }

    @Test("saving a place surfaces it in the saved-places stream")
    func savePropagatesToSavedStream() async throws {
        let world = TestWorld(
            cities: [Fixtures.cityDTO(id: "paris", name: "Paris")],
            places: [Fixtures.placeDTO(id: "eiffel", cityId: "paris")]
        )
        try await world.cityRepository.refreshCities()
        try await world.placeRepository.refreshPlaces(cityId: "paris")

        try world.placeRepository.setSaved(placeId: "eiffel", isSaved: true)
        let saved = await firstValue(of: world.savedPlaceRepository.observeSavedPlaces())
        #expect(saved?.count == 1)
        #expect(saved?.first?.isSaved == true)

        try world.savedPlaceRepository.removeSaved(placeId: "eiffel")
        let afterRemove = await firstValue(of: world.savedPlaceRepository.observeSavedPlaces())
        #expect(afterRemove?.isEmpty == true)
    }

    @Test("sync state reflects cached counts and freshness")
    func syncStateCounts() async throws {
        let world = TestWorld(
            cities: [Fixtures.cityDTO(id: "paris", name: "Paris")],
            places: [Fixtures.placeDTO(id: "eiffel", cityId: "paris"), Fixtures.placeDTO(id: "louvre", cityId: "paris")]
        )
        try await world.syncRepository.syncAll()

        let state = await firstValue(of: world.syncRepository.observeSyncState())
        let unwrapped = try #require(state)
        #expect(unwrapped.cachedCitiesCount == 1)
        #expect(unwrapped.cachedPlacesCount == 2)
        #expect(unwrapped.cacheStatus == .fresh)
        #expect(unwrapped.lastSuccessfulSync != nil)
    }

    @Test("syncAll records a failure when the service errors")
    func syncFailureRecorded() async throws {
        let world = TestWorld(serviceError: .offline)
        await #expect(throws: AppError.self) {
            try await world.syncRepository.syncAll()
        }
        let state = await firstValue(of: world.syncRepository.observeSyncState())
        #expect(state?.lastFailedSync != nil)
        #expect(state?.lastSuccessfulSync == nil)
    }

    @Test("clearCache drops cached data but preserves saved places")
    func clearCachePreservesSaved() async throws {
        let world = TestWorld(
            cities: [Fixtures.cityDTO(id: "paris", name: "Paris")],
            places: [Fixtures.placeDTO(id: "eiffel", cityId: "paris"), Fixtures.placeDTO(id: "louvre", cityId: "paris")]
        )
        try await world.syncRepository.syncAll()
        try world.placeRepository.setSaved(placeId: "eiffel", isSaved: true)

        try world.syncRepository.clearCache()

        let state = try #require(await firstValue(of: world.syncRepository.observeSyncState()))
        #expect(state.cachedCitiesCount == 0)
        #expect(state.cachedPlacesCount == 1)      // only the saved place remains
        #expect(state.savedPlacesCount == 1)
    }

    @Test("settings updates are observable")
    func settingsUpdates() async throws {
        let world = TestWorld()
        let initial = await firstValue(of: world.settingsRepository.observeSettings())
        #expect(initial == .default)

        world.settingsRepository.setTheme(.dark)
        world.settingsRepository.setAutoSync(false)
        world.settingsRepository.setCacheExpirationHours(48)

        let updated = try #require(await firstValue(of: world.settingsRepository.observeSettings()))
        #expect(updated.theme == .dark)
        #expect(updated.autoSyncEnabled == false)
        #expect(updated.cacheExpirationHours == 48)
    }
}
