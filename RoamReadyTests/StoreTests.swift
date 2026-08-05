//
//  StoreTests.swift
//  RoamReadyTests
//
//  Created by BitFuse on 05/08/2026.
//

import Testing
import Foundation
@testable import RoamReady

@Suite("SwiftData stores")
@MainActor
struct StoreTests {

    @Test("upsert inserts new cities and reads them back")
    func insertAndReadCities() throws {
        let world = TestWorld()
        try world.cityStore.upsert([Fixtures.cityDTO(id: "paris", name: "Paris"), Fixtures.cityDTO(id: "rome", name: "Rome")], now: world.clock.now)

        let cities = try world.cityStore.fetchAll()
        #expect(cities.count == 2)
        #expect(try world.cityStore.count() == 2)
        #expect(cities.map(\.name).sorted() == ["Paris", "Rome"])
    }

    @Test("upsert updates an existing city rather than duplicating")
    func upsertUpdatesInPlace() throws {
        let world = TestWorld()
        try world.cityStore.upsert([Fixtures.cityDTO(id: "paris", name: "Paris")], now: world.clock.now)
        try world.cityStore.upsert([Fixtures.cityDTO(id: "paris", name: "Paris Updated")], now: world.clock.now)

        let cities = try world.cityStore.fetchAll()
        #expect(cities.count == 1)
        #expect(cities.first?.name == "Paris Updated")
    }

    @Test("places upsert links to city and is fetched by city id")
    func insertAndReadPlaces() throws {
        let world = TestWorld()
        try world.cityStore.upsert([Fixtures.cityDTO(id: "paris", name: "Paris")], now: world.clock.now)
        let city = try world.cityStore.fetch(id: "paris")
        try world.placeStore.upsert(
            [Fixtures.placeDTO(id: "eiffel", cityId: "paris"), Fixtures.placeDTO(id: "louvre", cityId: "paris")],
            cityName: "Paris", city: city, now: world.clock.now
        )

        let places = try world.placeStore.fetch(cityId: "paris")
        #expect(places.count == 2)
        #expect(places.allSatisfy { $0.cityName == "Paris" })
        #expect(try world.placeStore.count() == 2)
    }

    @Test("save and unsave toggles the saved set")
    func saveAndUnsave() throws {
        let world = TestWorld()
        try world.placeStore.upsert([Fixtures.placeDTO(id: "eiffel", cityId: "paris")], cityName: "Paris", city: nil, now: world.clock.now)

        try world.placeStore.setSaved(id: "eiffel", isSaved: true)
        #expect(try world.placeStore.savedCount() == 1)
        #expect(try world.placeStore.fetchSaved().first?.id == "eiffel")

        try world.placeStore.setSaved(id: "eiffel", isSaved: false)
        #expect(try world.placeStore.savedCount() == 0)
    }

    @Test("clear-cache flow keeps saved places and drops everything else")
    func clearCachePreservesSaved() throws {
        let world = TestWorld()
        try world.cityStore.upsert([Fixtures.cityDTO(id: "paris")], now: world.clock.now)
        let city = try world.cityStore.fetch(id: "paris")
        try world.placeStore.upsert(
            [Fixtures.placeDTO(id: "eiffel", cityId: "paris"), Fixtures.placeDTO(id: "louvre", cityId: "paris")],
            cityName: "Paris", city: city, now: world.clock.now
        )
        try world.placeStore.setSaved(id: "eiffel", isSaved: true)

        // Simulate the SyncRepository clear-cache sequence.
        try world.placeStore.detachSavedFromCities()
        try world.placeStore.deleteUnsaved()
        try world.cityStore.deleteAll()

        #expect(try world.cityStore.count() == 0)
        #expect(try world.placeStore.count() == 1)
        #expect(try world.placeStore.fetchSaved().first?.id == "eiffel")
    }

    @Test("itinerary CRUD: create, add, visit, reorder, remove, delete")
    func itineraryCRUD() throws {
        let world = TestWorld()
        let itinerary = try world.itineraryStore.create(id: "it1", title: "Weekend", cityId: "paris", now: world.clock.now)

        try world.itineraryStore.addPlace(itineraryId: "it1", stopId: "s1", placeId: "eiffel", name: "Eiffel Tower")
        try world.itineraryStore.addPlace(itineraryId: "it1", stopId: "s2", placeId: "louvre", name: "Louvre")
        #expect(itinerary.places.count == 2)

        try world.itineraryStore.setVisited(stopId: "s1", isVisited: true)
        let visitedEntity = try world.itineraryStore.fetch(id: "it1")
        let visited = ItineraryMapper.toDomain(try #require(visitedEntity))
        #expect(visited.places.first(where: { $0.id == "s1" })?.isVisited == true)

        try world.itineraryStore.reorder(itineraryId: "it1", orderedStopIds: ["s2", "s1"])
        let reorderedEntity = try world.itineraryStore.fetch(id: "it1")
        let reordered = ItineraryMapper.toDomain(try #require(reorderedEntity))
        #expect(reordered.places.map(\.id) == ["s2", "s1"])

        try world.itineraryStore.removePlace(stopId: "s2")
        let afterRemove = try world.itineraryStore.fetch(id: "it1")
        #expect(try #require(afterRemove).places.count == 1)

        try world.itineraryStore.delete(id: "it1")
        #expect(try world.itineraryStore.fetchAll().isEmpty)
    }
}
