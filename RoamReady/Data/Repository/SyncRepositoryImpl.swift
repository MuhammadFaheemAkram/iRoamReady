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
        self.metadataStore = metadataStore
        self.cityRepository = cityRepository
        self.placeRepository = placeRepository
        self.networkMonitor = networkMonitor
        self.settings = settings
        self.observer = observer
        self.clock = clock
    }

    func observeSyncState() -> AsyncStream<SyncState> {
        AsyncStream { continuation in
            let id = UUID()
            let emit: @MainActor () -> Void = { [weak self] in
                guard let self else { return }
                continuation.yield(self.currentState())
            }

            emit()
            observer.addListener(id: id) { emit() }

            // Connectivity changes are a second source of state updates.
            let networkTask = Task { @MainActor [networkMonitor] in
                for await _ in networkMonitor.isOnline {
                    emit()
                }
            }

            continuation.onTermination = { [weak self] _ in
                networkTask.cancel()
                Task { @MainActor in self?.observer.removeListener(id: id) }
            }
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
