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
