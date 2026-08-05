//
//  CityDetailViewModel.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// UI state for the City Detail screen.
struct CityDetailState: Equatable {
    var isLoading = true
    var city: City? = nil
    var places: [Place] = []
    var isOnline = true
    var lastSyncText: String? = nil
    var errorMessage: String? = nil
}

/// Drives City Detail. Observes the single city and its places from the store,
/// and refreshes both from the remote service. The cached city renders instantly
/// (it was already loaded by Explore); places stream in as they're fetched.
@MainActor
@Observable
final class CityDetailViewModel {
    let cityId: String
    private(set) var state = CityDetailState()

    private var observeCity: ObserveCityDetailUseCase?
    private var observePlaces: ObservePlacesUseCase?
    private var refreshDetail: RefreshCityDetailUseCase?
    private var observeSync: ObserveSyncStateUseCase?
    private var isConfigured = false
    private var didInitialRefresh = false

    init(cityId: String) {
        self.cityId = cityId
    }

    func observe(environment: AppEnvironment) async {
        configure(environment)

        // Fetch the city's places on first appearance (Explore only caches the
        // city rows, not their places). Best-effort — offline just shows what's
        // cached.
        if !didInitialRefresh {
            didInitialRefresh = true
            Task { await refresh() }
        }

        async let cityLoop: Void = runCityLoop()
        async let placesLoop: Void = runPlacesLoop()
        async let syncLoop: Void = runSyncLoop()
        _ = await (cityLoop, placesLoop, syncLoop)
    }

    func refresh() async {
        state.errorMessage = nil
        do {
            try await refreshDetail?(id: cityId)
        } catch {
            state.errorMessage = (error as? AppError)?.errorDescription
                ?? "Couldn't refresh. Showing cached data."
        }
    }

    // MARK: - Private

    private func configure(_ environment: AppEnvironment) {
        guard !isConfigured else { return }
        observeCity = ObserveCityDetailUseCase(repository: environment.cityRepository)
        observePlaces = ObservePlacesUseCase(repository: environment.placeRepository)
        refreshDetail = RefreshCityDetailUseCase(
            cityRepository: environment.cityRepository,
            placeRepository: environment.placeRepository
        )
        observeSync = ObserveSyncStateUseCase(repository: environment.syncRepository)
        isConfigured = true
    }

    private func runCityLoop() async {
        guard let observeCity else { return }
        for await city in observeCity(id: cityId) {
            state.city = city
            state.isLoading = false
        }
    }

    private func runPlacesLoop() async {
        guard let observePlaces else { return }
        for await places in observePlaces(cityId: cityId) {
            state.places = places
        }
    }

    private func runSyncLoop() async {
        guard let observeSync else { return }
        for await sync in observeSync() {
            state.isOnline = sync.isOnline
            state.lastSyncText = sync.lastSuccessfulSync.map {
                RelativeTime.string(for: $0, relativeTo: Date())
            }
        }
    }
}
