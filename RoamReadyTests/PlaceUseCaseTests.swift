//
//  PlaceUseCaseTests.swift
//  RoamReadyTests
//
//  Created by BitFuse on 05/08/2026.
//

import Testing
import Foundation
@testable import RoamReady

@Suite("Place filtering, search & grouping use cases")
struct PlaceUseCaseTests {
    private func place(_ id: String, name: String, category: PlaceCategory, city: String = "Paris", desc: String = "") -> Place {
        Place(id: id, cityId: city.lowercased(), name: name, description: desc,
              category: category, imageURL: nil, rating: 4.5, isSaved: false, cityName: city)
    }

    private var places: [Place] {
        [place("eiffel", name: "Eiffel Tower", category: .landmark, desc: "Iron tower"),
         place("louvre", name: "Louvre", category: .museum, desc: "Art museum"),
         place("comptoir", name: "Le Comptoir", category: .food, desc: "Bistro")]
    }

    @Test("filter by category, nil means all")
    func filterByCategory() {
        let filter = FilterPlacesUseCase()
        #expect(filter(places, category: nil).count == 3)
        #expect(filter(places, category: .food).map(\.id) == ["comptoir"])
        #expect(filter(places, category: .nature).isEmpty)
    }

    @Test("search matches name, description, and category")
    func searchPlaces() {
        let search = SearchPlacesUseCase()
        #expect(search(places, query: "").count == 3)
        #expect(search(places, query: "eiffel").map(\.id) == ["eiffel"])
        #expect(search(places, query: "museum").map(\.id) == ["louvre"])   // description
        #expect(search(places, query: "food").map(\.id) == ["comptoir"])   // category title
    }

    @Test("group saved places by city, sorted")
    func groupSaved() {
        let group = GroupSavedPlacesUseCase()
        let mixed = [
            place("a", name: "A", category: .food, city: "Tokyo"),
            place("b", name: "B", category: .food, city: "Paris"),
            place("c", name: "C", category: .food, city: "Paris")
        ]
        let groups = group(mixed)
        #expect(groups.map(\.cityName) == ["Paris", "Tokyo"])
        #expect(groups.first?.places.count == 2)
        #expect(groups.first?.places.map(\.name) == ["B", "C"])
    }
}
