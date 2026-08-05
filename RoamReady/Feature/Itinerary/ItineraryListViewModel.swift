//
//  ItineraryListViewModel.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// A city the user can build an itinerary for (derived from their saved places).
struct CityRef: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
}

/// UI state for the Itinerary list screen.
struct ItineraryListState: Equatable {
    var isLoading = true
    var itineraries: [Itinerary] = []
    /// Cities that have at least one saved place — the only cities an itinerary
    /// can be built for.
    var availableCities: [CityRef] = []
}

/// Drives the Itinerary list: observes itineraries and saved places from the
/// store, and creates/deletes itineraries. Entirely offline.
@MainActor
@Observable
final class ItineraryListViewModel {
    private(set) var state = ItineraryListState()

    private var observeItineraries: ObserveItinerariesUseCase?
    private var observeSaved: ObserveSavedPlacesUseCase?
    private var create: CreateItineraryUseCase?
    private var delete: DeleteItineraryUseCase?
    private var isConfigured = false

    func observe(environment: AppEnvironment) async {
        configure(environment)
        async let itinerariesLoop: Void = runItinerariesLoop()
        async let savedLoop: Void = runSavedLoop()
        _ = await (itinerariesLoop, savedLoop)
    }

    @discardableResult
    func createItinerary(title: String, cityId: String) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !cityId.isEmpty else { return false }
        do {
            try create?(title: trimmed, cityId: cityId)
            return true
        } catch {
            return false
        }
    }

    func delete(_ itinerary: Itinerary) {
        try? delete?(id: itinerary.id)
    }

    // MARK: - Private

    private func configure(_ environment: AppEnvironment) {
        guard !isConfigured else { return }
        observeItineraries = ObserveItinerariesUseCase(repository: environment.itineraryRepository)
        observeSaved = ObserveSavedPlacesUseCase(repository: environment.savedPlaceRepository)
        create = CreateItineraryUseCase(repository: environment.itineraryRepository)
        delete = DeleteItineraryUseCase(repository: environment.itineraryRepository)
        isConfigured = true
    }

    private func runItinerariesLoop() async {
        guard let observeItineraries else { return }
        for await itineraries in observeItineraries() {
            state.itineraries = itineraries
            state.isLoading = false
        }
    }

    private func runSavedLoop() async {
        guard let observeSaved else { return }
        for await saved in observeSaved() {
            // Distinct cities among saved places, sorted by name.
            var seen = Set<String>()
            var refs: [CityRef] = []
            for place in saved where !seen.contains(place.cityId) {
                seen.insert(place.cityId)
                refs.append(CityRef(id: place.cityId, name: place.cityName))
            }
            state.availableCities = refs.sorted { $0.name < $1.name }
        }
    }
}
