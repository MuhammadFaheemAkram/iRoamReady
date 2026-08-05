//
//  CityRepositoryImpl.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import Foundation

/// Coordinates the city store (local source of truth) with the travel service
/// (remote) and settings (cache policy). Reads originate from SwiftData; refresh
/// writes remote data into SwiftData, which then re-emits to observers.
@MainActor
final class CityRepositoryImpl: CityRepository {
    private let store: CityStore
    private let service: TravelService
    private let observer: PersistenceObserver
    private let settings: SettingsStore
    private let clock: DateProvider

    init(
        store: CityStore,
        service: TravelService,
        observer: PersistenceObserver,
        settings: SettingsStore,
        clock: DateProvider
    ) {
        self.store = store
        self.service = service
        self.observer = observer
        self.settings = settings
        self.clock = clock
    }

    func observeCities() -> AsyncStream<[City]> {
        makeObservedStream(observer: observer) { [store, settings, clock] in
            let now = clock.now
            let policy = settings.current.cachePolicy
            let entities = (try? store.fetchAll()) ?? []
            return entities.map { CityMapper.toDomain($0, now: now, policy: policy) }
        }
    }

    func observeCity(id: String) -> AsyncStream<City?> {
        makeObservedStream(observer: observer) { [store, settings, clock] in
            let now = clock.now
            let policy = settings.current.cachePolicy
            guard let entity = try? store.fetch(id: id) else { return nil }
            return CityMapper.toDomain(entity, now: now, policy: policy)
        }
    }

    func refreshCities() async throws {
        let dtos = try await service.cities()
        try store.upsert(dtos, now: clock.now)
    }

    func refreshCity(id: String) async throws {
        let dto = try await service.cityDetails(id: id)
        try store.upsert([dto], now: clock.now)
    }
}
