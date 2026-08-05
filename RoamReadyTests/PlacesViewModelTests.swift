//
//  PlacesViewModelTests.swift
//  RoamReadyTests
//
//  Created by BitFuse on 05/08/2026.
//

import Testing
import Foundation
@testable import RoamReady

@Suite("Places & Saved view models")
@MainActor
struct PlacesViewModelTests {

    /// Seeds an environment and returns it once places for Paris are cached.
    private func seededEnvironment() async -> AppEnvironment {
        let env = AppEnvironment.preview()
        await env.bootstrap()
        return env
    }

    @Test("shows a city's places from the store")
    func showsPlaces() async {
        let env = await seededEnvironment()
        let model = PlacesViewModel(cityId: "paris")
        let task = Task { await model.observe(environment: env) }
        defer { task.cancel() }

        await waitUntil { model.state.places.count == 4 }
        #expect(model.state.totalPlaces == 4)
        #expect(model.state.places.allSatisfy { $0.cityId == "paris" })
    }

    @Test("category filter narrows the list")
    func categoryFilter() async {
        let env = await seededEnvironment()
        let model = PlacesViewModel(cityId: "paris")
        let task = Task { await model.observe(environment: env) }
        defer { task.cancel() }
        await waitUntil { model.state.places.count == 4 }

        model.selectedCategory = .food
        #expect(model.state.places.allSatisfy { $0.category == .food })
        #expect(model.state.places.count == 1)

        model.selectedCategory = nil
        #expect(model.state.places.count == 4)
    }

    @Test("search narrows the list")
    func searchFilter() async {
        let env = await seededEnvironment()
        let model = PlacesViewModel(cityId: "paris")
        let task = Task { await model.observe(environment: env) }
        defer { task.cancel() }
        await waitUntil { model.state.places.count == 4 }

        model.searchText = "louvre"
        #expect(model.state.places.map(\.name) == ["Louvre Museum"])
    }

    @Test("saving a place makes it available in the Saved screen, grouped by city")
    func saveShowsInSaved() async {
        let env = await seededEnvironment()

        let places = PlacesViewModel(cityId: "paris")
        let placesTask = Task { await places.observe(environment: env) }
        defer { placesTask.cancel() }
        await waitUntil { places.state.places.count == 4 }

        let saved = SavedViewModel()
        let savedTask = Task { await saved.observe(environment: env) }
        defer { savedTask.cancel() }
        await waitUntil { saved.state.isLoading == false }
        #expect(saved.state.isEmpty)

        let target = places.state.places.first { $0.name == "Eiffel Tower" }!
        places.toggleSave(target)

        await waitUntil { !saved.state.isEmpty }
        #expect(saved.state.groups.count == 1)
        #expect(saved.state.groups.first?.cityName == "Paris")
        #expect(saved.state.groups.first?.places.contains { $0.id == target.id } == true)

        // The Places list reflects the saved flag too (observed re-emission).
        await waitUntil { places.state.places.first { $0.id == target.id }?.isSaved == true }
        #expect(places.state.places.first { $0.id == target.id }?.isSaved == true)
    }

    @Test("removing a saved place empties the Saved screen")
    func removeSaved() async {
        let env = await seededEnvironment()

        let places = PlacesViewModel(cityId: "paris")
        let placesTask = Task { await places.observe(environment: env) }
        defer { placesTask.cancel() }
        await waitUntil { places.state.places.count == 4 }
        places.toggleSave(places.state.places[0])

        let saved = SavedViewModel()
        let savedTask = Task { await saved.observe(environment: env) }
        defer { savedTask.cancel() }
        await waitUntil { !saved.state.isEmpty }

        let place = saved.state.groups.first!.places.first!
        saved.remove(place)

        await waitUntil { saved.state.isEmpty }
        #expect(saved.state.isEmpty)
    }
}
