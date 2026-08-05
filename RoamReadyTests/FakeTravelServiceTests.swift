//
//  FakeTravelServiceTests.swift
//  RoamReadyTests
//
//  Created by BitFuse on 05/08/2026.
//

import Testing
import Foundation
@testable import RoamReady

@Suite("Fake travel service (bundled JSON + toggles)")
struct FakeTravelServiceTests {
    // Zero delay keeps tests fast; the bundled JSON is loaded from the host app.
    private func makeService(offline: Bool = false, error: Bool = false) -> FakeTravelService {
        FakeTravelService(
            configuration: .init(artificialDelay: .zero, shouldThrowError: error, simulateOffline: offline),
            bundle: .main
        )
    }

    @Test("decodes the bundled cities")
    func decodesCities() async throws {
        let cities = try await makeService().cities()
        #expect(cities.count == 5)
        #expect(cities.contains { $0.id == "paris" })
    }

    @Test("filters places by city id")
    func filtersPlacesByCity() async throws {
        let places = try await makeService().places(cityId: "paris")
        #expect(!places.isEmpty)
        #expect(places.allSatisfy { $0.cityId == "paris" })
    }

    @Test("cityDetails returns the matching city")
    func cityDetailsMatches() async throws {
        let city = try await makeService().cityDetails(id: "tokyo")
        #expect(city.name == "Tokyo")
    }

    @Test("offline toggle throws AppError.offline")
    func offlineThrows() async throws {
        await #expect(throws: AppError.offline) {
            try await makeService(offline: true).cities()
        }
    }

    @Test("error toggle throws a server error")
    func errorThrows() async throws {
        await #expect(throws: AppError.self) {
            try await makeService(error: true).cities()
        }
    }
}
