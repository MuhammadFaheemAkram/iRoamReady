//
//  PlacesViewModel.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// UI state for the Places screen.
struct PlacesState: Equatable {
    var isLoading = true
    var places: [Place] = []       // after category + search filtering
    var totalPlaces = 0            // unfiltered count, to distinguish empty vs no-match
    var isOnline = true
    var errorMessage: String? = nil
    var cityName = ""
}

/// Drives the Places screen: observes a city's places from the store, filters by
/// category and search locally, refreshes from the remote service, and toggles
/// the saved (offline) flag. Save/unsave writes to SwiftData and the observed
/// stream re-emits, so the bookmark state stays in sync everywhere.
@MainActor
@Observable
final class PlacesViewModel {
    let cityId: String
    private(set) var state = PlacesState()

    var searchText = "" {
        didSet { applyFilters() }
    }
    var selectedCategory: PlaceCategory? = nil {
        didSet { applyFilters() }
    }

    private var allPlaces: [Place] = []
    private let search = SearchPlacesUseCase()
    private let filter = FilterPlacesUseCase()

    private var observePlaces: ObservePlacesUseCase?
    private var refreshPlaces: RefreshPlacesUseCase?
    private var savePlace: SavePlaceUseCase?
    private var unsavePlace: UnsavePlaceUseCase?
    private var observeCity: ObserveCityDetailUseCase?
    private var observeSync: ObserveSyncStateUseCase?
    private var observeConnectivity: ObserveConnectivityUseCase?
    private var isConfigured = false
    private var didInitialRefresh = false

    init(cityId: String) {
        self.cityId = cityId
    }

    func observe(environment: AppEnvironment) async {
        configure(environment)

        if !didInitialRefresh {
            didInitialRefresh = true
            Task { await refresh() }
        }

        async let placesLoop: Void = runPlacesLoop()
        async let cityLoop: Void = runCityLoop()
        async let syncLoop: Void = runSyncLoop()
        async let connectivityLoop: Void = runConnectivityLoop()
        _ = await (placesLoop, cityLoop, syncLoop, connectivityLoop)
    }

    func refresh() async {
        state.errorMessage = nil
        do {
            try await refreshPlaces?(cityId: cityId)
        } catch {
            state.errorMessage = (error as? AppError)?.errorDescription
                ?? "Couldn't refresh. Showing cached data."
        }
    }

    /// Toggles a place's saved state. Local-only and instant — no network needed.
    func toggleSave(_ place: Place) {
        do {
            if place.isSaved {
                try unsavePlace?(placeId: place.id)
            } else {
                try savePlace?(placeId: place.id)
            }
        } catch {
            state.errorMessage = (error as? AppError)?.errorDescription ?? "Couldn't update saved places."
        }
    }

    // MARK: - Private

    private func configure(_ environment: AppEnvironment) {
        guard !isConfigured else { return }
        observePlaces = ObservePlacesUseCase(repository: environment.placeRepository)
        refreshPlaces = RefreshPlacesUseCase(repository: environment.placeRepository)
        savePlace = SavePlaceUseCase(repository: environment.placeRepository)
        unsavePlace = UnsavePlaceUseCase(repository: environment.placeRepository)
        observeCity = ObserveCityDetailUseCase(repository: environment.cityRepository)
        observeSync = ObserveSyncStateUseCase(repository: environment.syncRepository)
        observeConnectivity = ObserveConnectivityUseCase(monitor: environment.networkMonitor)
        isConfigured = true
    }

    private func runPlacesLoop() async {
        guard let observePlaces else { return }
        for await places in observePlaces(cityId: cityId) {
            allPlaces = places
            state.totalPlaces = places.count
            state.isLoading = false
            applyFilters()
        }
    }

    private func runCityLoop() async {
        guard let observeCity else { return }
        for await city in observeCity(id: cityId) {
            if let city { state.cityName = city.name }
            else if state.cityName.isEmpty { state.cityName = allPlaces.first?.cityName ?? "Places" }
        }
    }

    private func runSyncLoop() async {
        guard let observeSync else { return }
        for await sync in observeSync() {
            state.isOnline = sync.isOnline
        }
    }

    private func runConnectivityLoop() async {
        guard let observeConnectivity else { return }
        for await online in observeConnectivity() {
            state.isOnline = online
        }
    }

    private func applyFilters() {
        let byCategory = filter(allPlaces, category: selectedCategory)
        state.places = search(byCategory, query: searchText)
    }
}
