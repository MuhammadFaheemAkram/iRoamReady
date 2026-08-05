//
//  SavedViewModel.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// UI state for the Saved screen.
struct SavedState: Equatable {
    var isLoading = true
    var groups: [SavedCityGroup] = []
    var isOnline = true

    var isEmpty: Bool { groups.isEmpty }
}

/// Drives the Saved screen. Observes saved places from SwiftData and groups them
/// by city. This screen is fully offline: it never touches the network — reads
/// and removals go straight to the local store.
@MainActor
@Observable
final class SavedViewModel {
    private(set) var state = SavedState()

    private let group = GroupSavedPlacesUseCase()
    private var observeSaved: ObserveSavedPlacesUseCase?
    private var removeSaved: RemoveSavedPlaceUseCase?
    private var observeSync: ObserveSyncStateUseCase?
    private var isConfigured = false

    func observe(environment: AppEnvironment) async {
        configure(environment)

        async let savedLoop: Void = runSavedLoop()
        async let syncLoop: Void = runSyncLoop()
        _ = await (savedLoop, syncLoop)
    }

    func remove(_ place: Place) {
        try? removeSaved?(placeId: place.id)
    }

    // MARK: - Private

    private func configure(_ environment: AppEnvironment) {
        guard !isConfigured else { return }
        observeSaved = ObserveSavedPlacesUseCase(repository: environment.savedPlaceRepository)
        removeSaved = RemoveSavedPlaceUseCase(repository: environment.savedPlaceRepository)
        observeSync = ObserveSyncStateUseCase(repository: environment.syncRepository)
        isConfigured = true
    }

    private func runSavedLoop() async {
        guard let observeSaved else { return }
        for await places in observeSaved() {
            state.groups = group(places)
            state.isLoading = false
        }
    }

    private func runSyncLoop() async {
        guard let observeSync else { return }
        for await sync in observeSync() {
            state.isOnline = sync.isOnline
        }
    }
}
