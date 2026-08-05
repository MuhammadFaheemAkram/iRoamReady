//
//  ExploreViewModel.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// UI state for the Explore screen. A plain `Equatable` value the view renders;
/// every field is derived from the local store or the observed sync state.
struct ExploreState: Equatable {
    /// Starts `true`: the screen is loading until the store answers with its
    /// first snapshot (even an empty one). This avoids a first-launch flash of
    /// the empty state while the initial observation is being set up.
    var isLoading = true
    var isRefreshing = false
    var cities: [City] = []
    var isOnline = true
    var cacheStatus: CacheStatus = .empty
    var lastSyncText: String? = nil
    var errorMessage: String? = nil
}

/// Drives the Explore screen. Observes cities and sync state from the store,
/// applies search locally, and refreshes the remote data into the store.
///
/// Crucially, `refresh()` never assigns cities from a service response — it asks
/// the repository to write into SwiftData and lets the observed stream re-emit.
/// So even a failed refresh leaves the cached list intact.
@MainActor
@Observable
final class ExploreViewModel {
    private(set) var state = ExploreState()

    /// Search query bound to the toolbar search field; re-filters on change.
    var searchText = "" {
        didSet { applyFilter() }
    }

    private var allCities: [City] = []
    private let search = SearchCitiesUseCase()

    private var observeCities: ObserveCitiesUseCase?
    private var refreshCities: RefreshCitiesUseCase?
    private var observeSync: ObserveSyncStateUseCase?
    private var observeConnectivity: ObserveConnectivityUseCase?
    private var isConfigured = false

    /// Begins observing the store and sync state. Runs for the lifetime of the
    /// caller's task (the view's `.task`), so both loops are cancelled together
    /// when the view goes away.
    func observe(environment: AppEnvironment) async {
        configure(environment)
        if allCities.isEmpty { state.isLoading = true }

        async let citiesLoop: Void = runCitiesLoop()
        async let syncLoop: Void = runSyncLoop()
        async let connectivityLoop: Void = runConnectivityLoop()
        _ = await (citiesLoop, syncLoop, connectivityLoop)
    }

    /// Refreshes cities from the remote service into the store. Errors are shown
    /// without discarding cached data.
    func refresh() async {
        state.errorMessage = nil
        do {
            try await refreshCities?()
        } catch {
            state.errorMessage = (error as? AppError)?.errorDescription
                ?? "Couldn't refresh. Showing cached data."
        }
    }

    // MARK: - Private

    private func configure(_ environment: AppEnvironment) {
        guard !isConfigured else { return }
        observeCities = ObserveCitiesUseCase(repository: environment.cityRepository)
        refreshCities = RefreshCitiesUseCase(repository: environment.cityRepository)
        observeSync = ObserveSyncStateUseCase(repository: environment.syncRepository)
        observeConnectivity = ObserveConnectivityUseCase(monitor: environment.networkMonitor)
        isConfigured = true
    }

    private func runCitiesLoop() async {
        guard let observeCities else { return }
        for await cities in observeCities() {
            allCities = cities
            state.isLoading = false
            applyFilter()
        }
    }

    private func runSyncLoop() async {
        guard let observeSync else { return }
        for await sync in observeSync() {
            state.isOnline = sync.isOnline
            state.isRefreshing = sync.isSyncing
            state.cacheStatus = sync.cacheStatus
            state.lastSyncText = sync.lastSuccessfulSync.map {
                RelativeTime.string(for: $0, relativeTo: Date())
            }
        }
    }

    private func runConnectivityLoop() async {
        guard let observeConnectivity else { return }
        for await online in observeConnectivity() {
            state.isOnline = online
        }
    }

    private func applyFilter() {
        state.cities = search(allCities, query: searchText)
    }
}
