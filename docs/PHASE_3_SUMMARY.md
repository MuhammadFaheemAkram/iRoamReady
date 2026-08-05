# Phase 3 — Explore + City Details

## Phase Goal

Phase 2 built the offline-first data spine; Phase 3 puts a **face** on it. The goal is to prove the architecture end to end by shipping the first real screens — Explore and City Detail — where the UI observes SwiftData, search and refresh work, and every async surface models loading / success / empty / error / offline / stale. This is also where the `View → @Observable ViewModel → UseCase → Repository` chain appears in full.

## What Was Implemented

- **Use case layer** (`Domain/UseCase`): `ObserveCitiesUseCase`, `ObserveCityDetailUseCase`, `RefreshCitiesUseCase`, `RefreshCityDetailUseCase`, `SearchCitiesUseCase`, `ObservePlacesUseCase`, `RefreshPlacesUseCase`, `ObserveSyncStateUseCase`.
- **Design-system components**: `CityCard`, `CacheStatusChip`, `OfflineBanner`, `SyncStatusBanner`, `RoamTextField`, and a `RemoteImage` `AsyncImage` wrapper.
- **Explore feature**: `ExploreState`, `ExploreViewModel` (observes cities + sync state, local search, refresh), `ExploreView` (searchable, pull-to-refresh list with banners and loading/empty/error states).
- **City Detail feature**: `CityDetailState`, `CityDetailViewModel` (observes the city + its places, refreshes both), `CityDetailView` (hero, overview, travel tips, popular-places preview, "See all" link, last-sync info).
- **Connectivity-aware service**: `ConnectivityAwareTravelService` decorates the fake service so the offline toggle actually fails refreshes — making the offline-first error path real.
- **Navigation**: `ExploreTab` now hosts `ExploreView` and routes `Route.cityDetail` → `CityDetailView` via `navigationDestination`.
- **Tests**: search use case, Explore view model (cached, refresh, offline, search, failed-refresh-preserves-cache), City Detail view model, and a repository live-re-emission test. 35 total, all passing.

## iOS / Swift Concepts Demonstrated

- **`@Observable` view models** exposing read-only `state` and receiving intents (`refresh()`, `searchText`).
- **Consuming `AsyncStream` in the UI** — running two/three observation loops concurrently with `async let`, tied to the view's `.task` lifecycle so they cancel on disappear.
- **`.searchable` + `.refreshable`** for idiomatic search and pull-to-refresh.
- **Type-safe navigation** with `NavigationLink(value:)` + `navigationDestination(for:)`.
- **`AsyncImage`** with placeholder/failure phases (offline-tolerant images).
- **The decorator pattern** (`ConnectivityAwareTravelService`) layered over a protocol.
- **Deriving UI state from multiple observed streams** (cities + sync state) into one `Equatable` value.

## Data Flow (Phase 3)

```
ExploreView (.task)
  → ExploreViewModel.observe(environment:)
    → ObserveCitiesUseCase → CityRepository.observeCities() → SwiftData (AsyncStream)
    → ObserveSyncStateUseCase → SyncRepository.observeSyncState()
  → state.cities / banners  → view renders cached data immediately

Pull to refresh (.refreshable)
  → ExploreViewModel.refresh() → RefreshCitiesUseCase → CityRepository.refreshCities()
    → TravelService (JSON, off main actor) → SwiftData upsert → PersistenceObserver
    → observed stream re-emits → state.cities updates  (a failed refresh leaves cache intact)
```

## Offline-First Concepts Demonstrated

- **The UI reads only from the store.** Both view models populate their lists exclusively from `observe*` streams. `refresh()` never assigns a service response to state — it writes to SwiftData and waits for the re-emission.
- **Errors are non-destructive.** A failed refresh sets `errorMessage` (shown as an inline strip / full `ErrorView` only when there's nothing cached) while the cached list stays on screen. Proven by the `failedRefreshPreservesCache` test.
- **Freshness and connectivity are surfaced, not gating.** `CacheStatusChip`, `SyncStatusBanner` (stale/expired warning), and `OfflineBanner` communicate state; nothing blocks the user from browsing cached content offline.
- **Coherent offline demo.** `ConnectivityAwareTravelService` ties the fake network toggle to real refresh failures, so toggling offline both shows the banner and exercises the cache-preserving error path.
- **Cached-first City Detail.** The city renders instantly from cache (loaded by Explore); its places stream in after an on-appear refresh, and stay if you go offline.

## Important Files Added

| Path | Purpose |
|---|---|
| `Domain/UseCase/CityUseCases.swift` | Observe/refresh/search city use cases. |
| `Domain/UseCase/PlaceUseCases.swift` | Observe/refresh places use cases. |
| `Domain/UseCase/SyncUseCases.swift` | Observe sync state use case. |
| `Core/Networking/ConnectivityAwareTravelService.swift` | Fails requests when offline. |
| `Core/DesignSystem/Components/CityCard.swift` | City list cell. |
| `Core/DesignSystem/Components/CacheStatusChip.swift` | Freshness pill. |
| `Core/DesignSystem/Components/OfflineBanner.swift` | Offline notice. |
| `Core/DesignSystem/Components/SyncStatusBanner.swift` | Sync/last-updated strip. |
| `Core/DesignSystem/Components/RoamTextField.swift` | Styled text input. |
| `Core/DesignSystem/Components/RemoteImage.swift` | `AsyncImage` wrapper. |
| `Feature/Explore/ExploreViewModel.swift`, `ExploreView.swift` | Explore screen. |
| `Feature/CityDetail/CityDetailViewModel.swift`, `CityDetailView.swift` | City Detail screen. |
| `RoamReadyTests/SearchCitiesUseCaseTests.swift`, `ExploreViewModelTests.swift` | Phase 3 tests. |

## Important Types Added

| Type | Kind | Responsibility | Layer & why |
|---|---|---|---|
| `ExploreViewModel` / `CityDetailViewModel` | `@Observable @MainActor` class | Own screen state; observe + refresh | Feature — UI logic, no data-source knowledge. |
| `ExploreState` / `CityDetailState` | struct | Renderable snapshot | Feature — `Equatable` value the view reads. |
| `*UseCase` | struct | One named operation | Domain — decouples VM from repositories. |
| `ConnectivityAwareTravelService` | `nonisolated` class | Enforce offline failures | Core/Networking — decorator over `TravelService`. |
| `CityCard`, `CacheStatusChip`, banners, `RemoteImage` | `View` structs | Reusable UI | Core/DesignSystem — shared visual language. |

## Folder Structure Changes

Added `Domain/UseCase/`, `Feature/Explore/` (view + view model), and `Feature/CityDetail/`.

## Interview Notes

- **Q: How does a SwiftUI view consume an `AsyncStream` without leaking tasks?**
  A: Iterate it inside `.task { }`; SwiftUI cancels that task when the view disappears, which ends the `for await` loop and (via `onTermination`) unregisters the store listener.
- **Q: Why derive `isOnline`/`cacheStatus` from `SyncState` rather than from the cities?**
  A: They're cross-cutting and already computed once in `SyncRepository`; observing them keeps the banner consistent with the Sync Center and avoids recomputing freshness per screen.
- **Q: Why does a failed refresh not clear the list?**
  A: The list is bound to the SwiftData stream, not to the refresh result. `refresh()` only writes on success, so failure changes nothing observable except `errorMessage`.
- **Q: Why start `isLoading` as `true`?**
  A: The screen genuinely is loading until the store yields its first snapshot; defaulting to `true` avoids a flash of the empty state and makes "loading vs. empty" unambiguous.

## Learning Checklist

- ✅ Build `@Observable` view models with read-only state + intents
- ✅ Consume SwiftData-backed `AsyncStream`s in SwiftUI via `.task`
- ✅ Implement `.searchable` + `.refreshable`
- ✅ Model loading / success / empty / error / offline / stale states
- ✅ Preserve cached data across refresh failures
- ✅ Type-safe push navigation to a detail screen
- ✅ Test view models against an in-memory environment
- □ Places list + Saved offline access (Phase 4)

## Future Improvements

- Debounce search if it later hits a larger dataset or the network.
- Skeleton/redacted placeholders instead of a spinner during initial load.
- Record a sync timestamp on first seed so the banner reads consistently before the first manual sync (revisited with the Sync Center in Phase 5).

## Build & Test Status

✅ `xcodebuild build` succeeds. ✅ `xcodebuild test` — 35/35 passing across 6 suites. ✅ Verified in the simulator: Explore lists cached cities with freshness + last-updated; City Detail shows hero, overview, tips, and places preview.
