//
//  SyncUseCases.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Observe the combined sync/cache/connectivity state — used by the Explore
/// banners in Phase 3 and by the full Sync Center in Phase 5.
struct ObserveSyncStateUseCase {
    let repository: SyncRepository
    func callAsFunction() -> AsyncStream<SyncState> { repository.observeSyncState() }
}

/// Refresh all cities and their places from the remote service into the store.
struct SyncAllUseCase {
    let repository: SyncRepository
    func callAsFunction() async throws { try await repository.syncAll() }
}

/// Clear cached cities and unsaved places, preserving saved places.
struct ClearCacheUseCase {
    let repository: SyncRepository
    func callAsFunction() throws { try repository.clearCache() }
}

/// Observe live connectivity changes. Consumed as a structured loop by view
/// models so it's cancelled with the view's task (no long-lived leaks).
struct ObserveConnectivityUseCase {
    let monitor: NetworkMonitor
    func callAsFunction() -> AsyncStream<Bool> { monitor.isOnline }
}
