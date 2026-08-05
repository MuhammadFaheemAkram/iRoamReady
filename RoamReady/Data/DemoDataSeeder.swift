//
//  DemoDataSeeder.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Seeds the local store on first launch by running a real refresh through the
/// repositories — which means the initial data lands in SwiftData exactly the
/// same way a live sync would. This keeps the offline-first flow honest even for
/// the very first bytes the app ever shows.
@MainActor
struct DemoDataSeeder {
    let cityRepository: CityRepository
    let placeRepository: PlaceRepository
    let cityStore: CityStore

    /// Populates the store only if it is empty. Best-effort: on failure the app
    /// simply shows an empty state until the user refreshes.
    func seedIfNeeded() async {
        let isEmpty = ((try? cityStore.count()) ?? 0) == 0
        guard isEmpty else { return }
        do {
            try await cityRepository.refreshCities()
            let cityIds = (try? cityStore.fetchAll())?.map(\.id) ?? []
            for cityId in cityIds {
                try await placeRepository.refreshPlaces(cityId: cityId)
            }
        } catch {
            // Intentionally ignored — seeding is a convenience, not a requirement.
        }
    }
}
