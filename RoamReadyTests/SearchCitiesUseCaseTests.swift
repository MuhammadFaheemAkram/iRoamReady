//
//  SearchCitiesUseCaseTests.swift
//  RoamReadyTests
//
//  Created by BitFuse on 05/08/2026.
//

import Testing
import Foundation
@testable import RoamReady

@Suite("Search cities use case")
struct SearchCitiesUseCaseTests {
    private let search = SearchCitiesUseCase()

    private func city(_ id: String, name: String, country: String) -> City {
        City(id: id, name: name, country: country, description: "", imageURL: nil,
             travelTips: [], lastUpdated: Date(), cacheStatus: .fresh)
    }

    private var cities: [City] {
        [city("paris", name: "Paris", country: "France"),
         city("tokyo", name: "Tokyo", country: "Japan"),
         city("nyc", name: "New York", country: "United States")]
    }

    @Test("empty query returns all cities")
    func emptyQueryReturnsAll() {
        #expect(search(cities, query: "").count == 3)
        #expect(search(cities, query: "   ").count == 3)
    }

    @Test("matches by city name, case-insensitively")
    func matchesByName() {
        let result = search(cities, query: "par")
        #expect(result.map(\.id) == ["paris"])
        #expect(search(cities, query: "TOKYO").map(\.id) == ["tokyo"])
    }

    @Test("matches by country")
    func matchesByCountry() {
        #expect(search(cities, query: "japan").map(\.id) == ["tokyo"])
        #expect(search(cities, query: "united").map(\.id) == ["nyc"])
    }

    @Test("no match returns empty")
    func noMatch() {
        #expect(search(cities, query: "zzz").isEmpty)
    }
}
