//
//  ItineraryDetailViewModel.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// UI state for a single itinerary's detail screen.
struct ItineraryDetailState: Equatable {
    var isLoading = true
    var itinerary: Itinerary? = nil
    /// Saved places for this itinerary's city that aren't already added.
    var addablePlaces: [Place] = []
}

/// Drives the itinerary detail: observes the itinerary and the saved places for
/// its city, and performs add / remove / mark-visited / reorder — all against
/// the local store, fully offline.
@MainActor
@Observable
final class ItineraryDetailViewModel {
    let itineraryId: String
    private(set) var state = ItineraryDetailState()

    private var observeItineraries: ObserveItinerariesUseCase?
    private var observeSaved: ObserveSavedPlacesUseCase?
    private var addPlace: AddPlaceToItineraryUseCase?
    private var removePlace: RemovePlaceFromItineraryUseCase?
    private var markVisited: MarkPlaceVisitedUseCase?
    private var reorder: ReorderItineraryUseCase?
    private var isConfigured = false

    private var allSaved: [Place] = []

    init(itineraryId: String) {
        self.itineraryId = itineraryId
    }

    func observe(environment: AppEnvironment) async {
        configure(environment)
        async let itinerariesLoop: Void = runItinerariesLoop()
        async let savedLoop: Void = runSavedLoop()
        _ = await (itinerariesLoop, savedLoop)
    }

    func add(_ place: Place) {
        try? addPlace?(itineraryId: itineraryId, place: place)
    }

    func removeStop(_ stop: ItineraryPlace) {
        try? removePlace?(stopId: stop.id)
    }

    func toggleVisited(_ stop: ItineraryPlace) {
        try? markVisited?(stopId: stop.id, isVisited: !stop.isVisited)
    }

    /// Persists a new stop order. The view computes the order from the drag
    /// gesture (keeping SwiftUI's `move` out of the view model).
    func reorderStops(_ orderedStopIds: [String]) {
        try? reorder?(itineraryId: itineraryId, orderedStopIds: orderedStopIds)
    }

    // MARK: - Private

    private func configure(_ environment: AppEnvironment) {
        guard !isConfigured else { return }
        observeItineraries = ObserveItinerariesUseCase(repository: environment.itineraryRepository)
        observeSaved = ObserveSavedPlacesUseCase(repository: environment.savedPlaceRepository)
        addPlace = AddPlaceToItineraryUseCase(repository: environment.itineraryRepository)
        removePlace = RemovePlaceFromItineraryUseCase(repository: environment.itineraryRepository)
        markVisited = MarkPlaceVisitedUseCase(repository: environment.itineraryRepository)
        reorder = ReorderItineraryUseCase(repository: environment.itineraryRepository)
        isConfigured = true
    }

    private func runItinerariesLoop() async {
        guard let observeItineraries else { return }
        for await itineraries in observeItineraries() {
            state.itinerary = itineraries.first { $0.id == itineraryId }
            state.isLoading = false
            recomputeAddable()
        }
    }

    private func runSavedLoop() async {
        guard let observeSaved else { return }
        for await saved in observeSaved() {
            allSaved = saved
            recomputeAddable()
        }
    }

    private func recomputeAddable() {
        guard let itinerary = state.itinerary else {
            state.addablePlaces = []
            return
        }
        let addedPlaceIds = Set(itinerary.places.map(\.placeId))
        state.addablePlaces = allSaved.filter { $0.cityId == itinerary.cityId && !addedPlaceIds.contains($0.id) }
    }
}
