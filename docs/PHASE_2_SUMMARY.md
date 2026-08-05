# Phase 2 — Core Data + Offline Foundation

## Phase Goal

Phase 1 gave the app a shell; Phase 2 gives it a **spine**. The goal is to stand up the entire offline-first data stack — local persistence, a fake remote, connectivity monitoring, cache policy, and the repositories that tie them together — so that from here on every feature reads from **SwiftData as the single source of truth** and the network only ever *writes into* that store. Nothing in this phase draws UI; it builds the machinery the UI will observe.

## What Was Implemented

- **Domain models** (`City`, `Place`, `PlaceCategory`, `Itinerary`/`ItineraryPlace`, `SyncState`, `AppSettings`/`AppTheme`, `CacheStatus`, `CachePolicy`) — plain `Sendable` value types.
- **DTOs** (`CityDTO`, `PlaceDTO`) matching the bundled JSON.
- **SwiftData `@Model` entities** (`CityEntity`, `PlaceEntity`, `ItineraryEntity`, `ItineraryPlaceEntity`, `SyncMetadata`) + a `PersistenceController` that builds the `ModelContainer`.
- **Mappers** (`CityMapper`, `PlaceMapper`, `ItineraryMapper`) translating DTO → entity → domain.
- **Stores** (`CityStore`, `PlaceStore`, `ItineraryStore`, `SyncMetadataStore`) — low-level SwiftData CRUD that notifies a shared `PersistenceObserver` on every commit.
- **Observation mechanism** — `PersistenceObserver` + `makeObservedStream`, turning SwiftData into an `AsyncStream` source of truth.
- **Fake remote** — `TravelService` protocol + `FakeTravelService` (bundled `cities.json` / `places.json`, simulated delay, offline/error toggles).
- **Network monitoring** — `NetworkMonitor` protocol with a real `NWPathMonitor`-backed impl and a togglable `FakeNetworkMonitor`, both fanning out via `AsyncValueBroadcaster`.
- **Cache policy** — `CachePolicy` computes `CacheStatus` (fresh/stale/expired/empty) from a timestamp and expiration window.
- **Repositories** — protocols in the domain layer + implementations in the data layer for cities, places, saved places, itineraries, sync, and settings.
- **Settings storage** — `SettingsStore` (UserDefaults-backed, observable).
- **DI + seed** — `AppEnvironment` wires the whole graph; `DemoDataSeeder` populates the store on first launch by running a real refresh.
- **Tests** — 24 Swift Testing cases (cache policy, SwiftData stores, repositories/offline flow, fake service).

## iOS / Swift Concepts Demonstrated

- **SwiftData** — `@Model`, `@Attribute(.unique)`, `@Relationship` (cascade + inverse), `ModelContainer`/`ModelContext`, `FetchDescriptor` + `#Predicate`, in-memory stores for tests.
- **`AsyncStream` as an observation primitive** — replaying a snapshot on subscribe, then re-emitting on change; multi-consumer fan-out via a broadcaster.
- **Swift 6 strict concurrency** — `Sendable` value types marked `nonisolated`; `@MainActor` isolation for store/repository types; `nonisolated` service/monitor types that run off the main actor; `@unchecked Sendable` with an explicit lock for the broadcaster.
- **Protocol-oriented DI** — every data source hidden behind a protocol and injected from one composition root.
- **`Duration`** for a type-safe cache-expiration window.
- **`NWPathMonitor`** for real connectivity.

## Data Flow (Phase 2)

```
observe (read path):
  Repository.observeX()  →  makeObservedStream(PersistenceObserver)
    → Store.fetch (SwiftData)  → Mapper.toDomain  → AsyncStream yields domain values

refresh (write path):
  Repository.refreshX()  → TravelService (bundled JSON, off main actor)
    → Store.upsert (SwiftData save)  → PersistenceObserver.notifyChange()
    → every active observed stream re-fetches & re-emits
```

## Offline-First Concepts Demonstrated

- **Single source of truth**: the read and write paths are physically separate — reads can only come from SwiftData via `makeObservedStream`, and the service is reachable only from `refresh*`/`syncAll`. The network cannot reach the UI without going through the store first.
- **Write-through caching**: `refreshCities`/`refreshPlaces` upsert remote data into SwiftData and let the store re-emit; callers never receive service results directly.
- **Cache freshness as first-class state**: `CachePolicy` → `CacheStatus` makes "fresh / stale / expired / empty" explicit and testable, derived at read time from `lastUpdated`.
- **Preserving user-owned data offline**: `isSaved` is never overwritten by a refresh, and `clearCache` deliberately protects saved places (detaching them before deleting the rest) so the Saved tab keeps working with no network.
- **Connectivity as an observable input**, not a gate: `SyncState.isOnline` comes from the monitor and flows into the store-derived state rather than blocking reads.

## Important Files Added

| Path | Purpose |
|---|---|
| `Core/Common/AppError.swift` | Stable error type surfaced to domain/UI. |
| `Core/Common/DateProvider.swift` | Injectable clock for deterministic freshness tests. |
| `Core/Common/RelativeTime.swift` | "2 hours ago" formatting. |
| `Domain/Model/*.swift` | Domain value types + cache/sync/settings models. |
| `Core/Networking/DTOs.swift`, `TravelService.swift`, `FakeTravelService.swift` | Remote contract + fake impl. |
| `Core/Networking/Resources/{cities,places}.json` | Bundled demo data. |
| `Core/Persistence/Entities.swift` | SwiftData `@Model` types (incl. `SyncMetadata`). |
| `Core/Persistence/PersistenceController.swift` | Builds the `ModelContainer`. |
| `Core/Persistence/PersistenceObserver.swift`, `ObservedStream.swift` | Change bus + observed-stream builder. |
| `Core/Persistence/{City,Place,Itinerary,SyncMetadata}Store.swift` | Low-level SwiftData access. |
| `Core/Sync/AsyncValueBroadcaster.swift`, `NetworkMonitor.swift` | Multi-consumer broadcast + connectivity. |
| `Core/Storage/SettingsStore.swift` | UserDefaults-backed observable settings. |
| `Data/Mapper/*.swift` | DTO ↔ entity ↔ domain mapping. |
| `Data/Repository/*.swift` | Six repository implementations. |
| `Data/DemoDataSeeder.swift` | First-launch seed via a real refresh. |
| `DI/AppEnvironment.swift` | Composition root wiring the graph. |
| `RoamReadyTests/*.swift` | 24 tests + in-memory test harness. |

## Important Types Added

| Type | Kind | Responsibility | Layer & why |
|---|---|---|---|
| `CachePolicy` | struct | Turns a timestamp into a `CacheStatus` | Domain — pure, testable rule. |
| `CityEntity`/`PlaceEntity`/… | `@Model` class | On-device persistence | Core/Persistence — bridges to Core Data. |
| `PersistenceObserver` | `@MainActor` class | In-process change bus | Core/Persistence — enables store observation. |
| `TravelService` / `FakeTravelService` | protocol / `nonisolated` class | Remote contract + fake | Core/Networking — swappable for `URLSession`. |
| `NetworkMonitor` + impls | protocol / classes | Connectivity | Core/Sync — abstracted for the demo toggle. |
| `AsyncValueBroadcaster` | `nonisolated` class | Multi-consumer value fan-out | Core/Sync — `AsyncStream` is single-consumer. |
| `*RepositoryImpl` | `@MainActor` class | Coordinate store + service + settings | Data — the offline-first read/write split. |
| `AppEnvironment` | `@Observable` class | Composition root | DI — the one wiring point. |

## Folder Structure Changes

Added `Domain/{Model,Repository}`, `Data/{Mapper,Repository}`, `Core/Networking` (+ `Resources`), `Core/Persistence`, `Core/Sync`, `Core/Storage`, and the `RoamReadyTests` target.

## Interview Notes

- **Q: How do you observe SwiftData changes as a stream on iOS 17?**
  A: There's no first-party query-as-stream API, so since every write goes through a store, we publish changes on a `PersistenceObserver`; each observed stream re-fetches and re-emits on notification. Emissions are idempotent snapshots.
- **Q: Why keep DTO, `@Model`, and domain types separate?**
  A: Each changes for different reasons (wire format, storage schema, UI needs). Mappers isolate those changes; e.g. `PlaceEntity.summary` avoids the `NSObject.description` clash without leaking into the domain `Place.description`.
- **Q: How does Swift 6 strict concurrency shape this layer?**
  A: UI-touching types (stores, repositories) are `@MainActor`; value types are `nonisolated Sendable`; the service and monitors are `nonisolated` so they run off the main actor; the broadcaster is `@unchecked Sendable` guarded by a lock.
- **Q: How do you avoid the network driving the UI?**
  A: Reads are only reachable via `observe*` (SwiftData); the service is only reachable via `refresh*`/`syncAll`, which write to the store. There is no code path from a service response straight to a view.
- **Q: Why did the batch delete fail, and how did you fix it?**
  A: `delete(model:where:)` can't satisfy the mandatory inverse-relationship nullify on `PlaceEntity.city`. Fetching and deleting per-object lets SwiftData apply the cascade/nullify rules correctly.

## Learning Checklist

- ✅ Model data with SwiftData `@Model`, unique constraints, and relationships
- ✅ Build a `ModelContainer` (on-disk + in-memory)
- ✅ Separate DTO / entity / domain with mappers
- ✅ Expose SwiftData as an `AsyncStream` source of truth
- ✅ Implement a protocol-based fake service with delay + error/offline toggles
- ✅ Abstract connectivity behind a protocol (real + fake)
- ✅ Compute cache freshness from a policy
- ✅ Wire everything through one composition root
- ✅ Write SwiftData + repository tests with an in-memory container
- □ Build the Explore/City feature on top of this (Phase 3)

## Future Improvements

- Swap `FakeTravelService` for a real `URLSession` client — no caller changes required.
- Consider SwiftData's history tracking (when targeting newer OSes) to replace the manual `PersistenceObserver`.
- Add background sync via `BGTaskScheduler` and honor the `autoSync` setting.
- Batch-friendly cache clearing if the dataset grows large.

## Build & Test Status

✅ `xcodebuild build` succeeds. ✅ `xcodebuild test` — 24/24 passing across 4 suites.
