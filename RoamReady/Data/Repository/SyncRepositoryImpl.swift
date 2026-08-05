//
//  SyncRepositoryImpl.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Computes the combined `SyncState` and orchestrates full syncs and cache
/// clears. This is the brain of the Sync Center: it reads counts and freshness
/// from the local stores, connectivity from the network monitor, and history
/// from sync metadata — never letting the network directly drive the UI.
@MainActor
final class SyncRepositoryImpl: SyncRepository {
    private let cityStore: CityStore
    private let placeStore: PlaceStore
    private let itineraryStore: ItineraryStore
    private let metadataStore: SyncMetadataStore
    private let cityRepository: CityRepository
    private let placeRepository: PlaceRepository
    private let networkMonitor: NetworkMonitor
    private let settings: SettingsStore
    private let observer: PersistenceObserver
    private let clock: DateProvider

    /// Transient in-progress flag surfaced through `SyncState.isSyncing`.
    private var isSyncing = false

    init(
        cityStore: CityStore,
        placeStore: PlaceStore,
        itineraryStore: ItineraryStore,
        metadataStore: SyncMetadataStore,
        cityRepository: CityRepository,
        placeRepository: PlaceRepository,
        networkMonitor: NetworkMonitor,
        settings: SettingsStore,
        observer: PersistenceObserver,
        clock: DateProvider
    ) {
        self.cityStore = cityStore
        self.placeStore = placeStore
        self.itineraryStore = itineraryStore
        self.metadataStore = metadataStore
        self.cityRepository = cityRepository
        self.placeRepository = placeRepository
        self.networkMonitor = networkMonitor
        self.settings = settings
        self.observer = observer
        self.clock = clock
    }

    /// Sync state is derived from the local stores, sync metadata, and the
    /// current connectivity snapshot — all read inside the observed fetch. It
    /// re-emits on any store change. Live connectivity toggles are observed
    /// separately by view models (via `ObserveConnectivityUseCase`) so this
    /// stream stays purely store-driven and free of long-lived tasks.
    func observeSyncState() -> AsyncStream<SyncState> {
        makeObservedStream(observer: observer) { [weak self] in
            self?.currentState() ?? .empty
        }
    }

    func syncAll() async throws {
        setSyncing(true)
        defer { setSyncing(false) }
        do {
            try await cityRepository.refreshCities()
            let cityIds = (try? cityStore.fetchAll())?.map(\.id) ?? []
            for cityId in cityIds {
                try await placeRepository.refreshPlaces(cityId: cityId)
            }
            try metadataStore.recordSuccess(at: clock.now)
        } catch {
            try? metadataStore.recordFailure(at: clock.now)
            throw error
        }
    }

    func clearCache() throws {
        // Protect saved places from the cascade delete, drop everything else.
        try placeStore.detachSavedFromCities()
        try placeStore.deleteUnsaved()
        try cityStore.deleteAll()
    }

    func resetDemoData() async throws {
        // Full wipe — including saved places and itineraries — then re-seed.
        try itineraryStore.deleteAll()
        try placeStore.deleteAll()
        try cityStore.deleteAll()
        try metadataStore.reset()
        try await syncAll()
    }

    // MARK: - State

    private func setSyncing(_ value: Bool) {
        isSyncing = value
        // Reuse the change bus so observers re-emit with the new progress flag.
        observer.notifyChange()
    }

    private func currentState() -> SyncState {
        let now = clock.now
        let policy = settings.current.cachePolicy
        let cities = (try? cityStore.fetchAll()) ?? []
        let oldestUpdate = cities.map(\.lastUpdated).min()
        let cacheStatus: CacheStatus = cities.isEmpty ? .empty : policy.status(lastUpdated: oldestUpdate, now: now)
        let metadata = (try? metadataStore.fetch()) ?? nil

        return SyncState(
            isOnline: networkMonitor.isCurrentlyOnline,
            isSyncing: isSyncing,
            lastSuccessfulSync: metadata?.lastSuccessfulSync,
            lastFailedSync: metadata?.lastFailedSync,
            cacheStatus: cacheStatus,
            cachedCitiesCount: cities.count,
            cachedPlacesCount: (try? placeStore.count()) ?? 0,
            savedPlacesCount: (try? placeStore.savedCount()) ?? 0
        )
    }
}
