//
//  AppEnvironment.swift
//  RoamReady
//
//  Created by BitFuse on 05/08/2026.
//

import SwiftUI
import SwiftData

/// The app's single composition root.
///
/// This is the one place where concrete implementations are constructed and
/// wired together. Features depend only on the repository *protocols* exposed
/// here and receive them via the SwiftUI environment, so nothing reaches for a
/// global singleton and every dependency can be swapped for a fake in tests or
/// previews.
///
/// The offline-first wiring lives here too: the SwiftData `ModelContainer` (the
/// single source of truth), the fake travel service, the network monitor, the
/// settings store, and the six repositories that connect them.
@Observable
@MainActor
final class AppEnvironment {
    // Repositories — the only surface features are allowed to touch.
    let cityRepository: CityRepository
    let placeRepository: PlaceRepository
    let savedPlaceRepository: SavedPlaceRepository
    let itineraryRepository: ItineraryRepository
    let syncRepository: SyncRepository
    let settingsRepository: SettingsRepository

    /// Connectivity source. In this demo it is the fake monitor so the offline
    /// experience can be toggled from the UI; `demoNetworkControl` exposes that
    /// control when available.
    let networkMonitor: NetworkMonitor
    /// Non-nil when the app is running against the togglable fake monitor.
    let demoNetworkControl: FakeNetworkMonitor?

    // Retained so the container and its context outlive the repositories.
    private let modelContainer: ModelContainer
    private let seeder: DemoDataSeeder

    private init(
        modelContainer: ModelContainer,
        service: TravelService,
        networkMonitor: NetworkMonitor,
        demoNetworkControl: FakeNetworkMonitor?,
        settingsDefaults: UserDefaults,
        clock: DateProvider
    ) {
        self.modelContainer = modelContainer
        self.networkMonitor = networkMonitor
        self.demoNetworkControl = demoNetworkControl

        let context = modelContainer.mainContext
        let observer = PersistenceObserver()

        // Stores (low-level SwiftData access).
        let cityStore = CityStore(context: context, observer: observer)
        let placeStore = PlaceStore(context: context, observer: observer)
        let itineraryStore = ItineraryStore(context: context, observer: observer)
        let metadataStore = SyncMetadataStore(context: context, observer: observer)
        let settingsStore = SettingsStore(defaults: settingsDefaults)

        // Repositories.
        let cityRepo = CityRepositoryImpl(
            store: cityStore, service: service, observer: observer, settings: settingsStore, clock: clock
        )
        let placeRepo = PlaceRepositoryImpl(
            store: placeStore, cityStore: cityStore, service: service, observer: observer, clock: clock
        )
        self.cityRepository = cityRepo
        self.placeRepository = placeRepo
        self.savedPlaceRepository = SavedPlaceRepositoryImpl(store: placeStore, observer: observer)
        self.itineraryRepository = ItineraryRepositoryImpl(store: itineraryStore, observer: observer, clock: clock)
        self.settingsRepository = SettingsRepositoryImpl(store: settingsStore)
        self.syncRepository = SyncRepositoryImpl(
            cityStore: cityStore,
            placeStore: placeStore,
            itineraryStore: itineraryStore,
            metadataStore: metadataStore,
            cityRepository: cityRepo,
            placeRepository: placeRepo,
            networkMonitor: networkMonitor,
            settings: settingsStore,
            observer: observer,
            clock: clock
        )

        self.seeder = DemoDataSeeder(cityRepository: cityRepo, placeRepository: placeRepo, cityStore: cityStore)
    }

    /// Seeds first-launch demo data. Safe to call on every launch — it no-ops
    /// once the store is populated.
    func bootstrap() async {
        await seeder.seedIfNeeded()
    }

    // MARK: - Factories

    /// Production configuration: on-disk SwiftData store, fake travel service,
    /// and a togglable fake network monitor for the offline demo.
    static func live() -> AppEnvironment {
        let monitor = FakeNetworkMonitor()
        let service = ConnectivityAwareTravelService(wrapping: FakeTravelService(), monitor: monitor)
        return AppEnvironment(
            modelContainer: PersistenceController.makeContainer(inMemory: false),
            service: service,
            networkMonitor: monitor,
            demoNetworkControl: monitor,
            settingsDefaults: .standard,
            clock: SystemDateProvider()
        )
    }

    /// Lightweight configuration for SwiftUI previews and tests: in-memory store,
    /// zero-latency service, and an isolated defaults suite.
    static func preview() -> AppEnvironment {
        let monitor = FakeNetworkMonitor()
        let service = ConnectivityAwareTravelService(
            wrapping: FakeTravelService(configuration: .init(artificialDelay: .zero)),
            monitor: monitor
        )
        return AppEnvironment(
            modelContainer: PersistenceController.makeContainer(inMemory: true),
            service: service,
            networkMonitor: monitor,
            demoNetworkControl: monitor,
            settingsDefaults: UserDefaults(suiteName: "roamready.preview") ?? .standard,
            clock: SystemDateProvider()
        )
    }
}
