# Phase 5 — Itinerary + Sync Center

## Phase Goal

Complete the feature set with the two screens that most exercise the offline-first foundation from opposite ends: **Itinerary** (a fully-offline, user-authored CRUD surface built entirely from saved places) and **Sync Center** (the dashboard that makes the whole sync/cache/connectivity machinery visible and controllable). This phase also hardened the concurrency model after a real debugging exercise.

## What Was Implemented

- **Itinerary use cases**: `ObserveItinerariesUseCase`, `CreateItineraryUseCase`, `DeleteItineraryUseCase`, `AddPlaceToItineraryUseCase`, `RemovePlaceFromItineraryUseCase`, `MarkPlaceVisitedUseCase`, `ReorderItineraryUseCase`.
- **Sync use cases**: `SyncAllUseCase`, `ClearCacheUseCase`, `ObserveConnectivityUseCase` (structured connectivity observation).
- **Itinerary feature**: list screen (create via sheet, delete via swipe, progress summary) and detail screen (add saved places, mark visited, swipe-remove, drag-reorder via `EditButton` + `onMove`).
- **Sync Center feature**: connectivity status + demo toggle, cache freshness, last successful/failed sync, cached-cities/places/saved counts, **Sync Now**, **Clear Cache** (with a confirmation dialog), and a session activity log.
- **Navigation**: added `Route.itineraryDetail`; centralised route resolution in `RouteDestination` so every tab shares one exhaustive mapping.
- **Concurrency hardening**: replaced an unstructured task inside `observeSyncState` with structured `async let` connectivity loops in the view models (fixing a test-process hang).
- **Tests**: itinerary full-CRUD flow, available-cities derivation, and Sync Center sync-success / sync-failure / clear-cache / offline-toggle. 49 total, all passing.

## iOS / Swift Concepts Demonstrated

- **Editable `List`s**: `onMove` reordering, `swipeActions`, `EditButton`, sections.
- **Sheets & forms**: `.sheet`, `Form`, `Picker`, and a reused `RoamTextField` for creation flows.
- **`.confirmationDialog`** for a destructive action.
- **Structured concurrency for observation**: running multiple `AsyncStream` loops with `async let` tied to the view's `.task`, so they cancel cleanly — contrasted with an unstructured `Task` that leaked.
- **Separating configuration from the run loop** (`configure` + `observe`) so intents are safe to call deterministically (used by tests).
- **Deriving domain data**: grouping/distinct-by for available cities; computing reorder from a drag gesture in the view (keeping SwiftUI's `move` out of the view model).

## Data Flow (Phase 5)

```
Itinerary (offline CRUD):
  ItineraryDetailView → ItineraryDetailViewModel.add/remove/toggleVisited/reorder
    → *ItineraryUseCase → ItineraryRepository → ItineraryStore (SwiftData write)
    → PersistenceObserver → observeItineraries re-emits → view updates

Sync Center:
  SyncCenterView (Sync Now) → SyncCenterViewModel.syncNow → SyncAllUseCase
    → SyncRepository.syncAll → refresh cities + places → SwiftData writes + SyncMetadata
    → PersistenceObserver → observeSyncState re-emits → counts / last-sync update
  Demo toggle → NetworkMonitor → ObserveConnectivityUseCase (structured loop) → isOnline
```

## Offline-First Concepts Demonstrated

- **Itinerary is fully offline.** It's assembled entirely from saved places and the local itinerary store; no code path touches the network. Reorder, visited, add, and remove are pure SwiftData writes that re-emit.
- **Saved places are the offline substrate.** You can only build an itinerary for a city you've saved places in (`availableCities` derives from the saved set), reinforcing that offline-usable data drives the feature.
- **Sync Center makes the model observable.** Every quantity it shows — cached counts, freshness, sync history, connectivity — is read from the store or the monitor, never fabricated, so it's a faithful window into the single source of truth.
- **Coherent offline demo.** Toggling connectivity here flips the whole app: banners appear elsewhere, and **Sync Now** fails gracefully (logged, `lastFailedSync` recorded) while cached data stays intact. Clearing the cache visibly drops cached counts to zero but keeps saved places.

## Debugging Note: the leaked task (a real fix worth remembering)

The Sync Center tests initially caused the **test process to hang on exit** even though every test passed. Root cause: `observeSyncState` spawned an *unstructured* `Task` inside its `AsyncStream` builder to watch connectivity. When the consuming view-model task was cancelled, that inner task wasn't reliably torn down, so it kept the broadcaster stream alive and the xctest host never exited.

**Fix**: remove the unstructured task; observe connectivity with a **structured** `async let` loop inside each view model's `observe(...)`, so it's cancelled together with the view's `.task`. Lesson: prefer structured concurrency (`async let` / task groups tied to a scope) over detached `Task {}` for long-lived observation — the scope guarantees cancellation and cleanup.

## Important Files Added

| Path | Purpose |
|---|---|
| `Domain/UseCase/ItineraryUseCases.swift` | Itinerary CRUD use cases. |
| `Domain/UseCase/SyncUseCases.swift` (extended) | Sync-all, clear-cache, observe-connectivity. |
| `Feature/Itinerary/ItineraryListViewModel.swift`, `ItineraryView.swift` | Itinerary list + create sheet. |
| `Feature/Itinerary/ItineraryDetailViewModel.swift`, `ItineraryDetailView.swift` | Stops, add/visit/reorder/remove. |
| `Feature/SyncCenter/SyncCenterViewModel.swift`, `SyncCenterView.swift` | Sync dashboard. |
| `App/RouteDestination.swift` | Centralised route → screen mapping. |
| `RoamReadyTests/ItinerarySyncTests.swift` | Phase 5 tests. |

## Important Types Added

| Type | Kind | Responsibility | Layer & why |
|---|---|---|---|
| `ItineraryListViewModel` / `ItineraryDetailViewModel` | `@Observable @MainActor` class | Itinerary screen state + intents | Feature. |
| `SyncCenterViewModel` | `@Observable @MainActor` class | Sync dashboard state + actions | Feature. |
| `SyncLogEntry` | struct | One activity-log line | Feature — session-only. |
| `ObserveConnectivityUseCase` | struct | Structured connectivity stream | Domain — leak-free network observation. |
| `RouteDestination` | `View` | Route → screen resolver | App — one exhaustive switch. |

## Folder Structure Changes

Populated `Feature/Itinerary/` and `Feature/SyncCenter/` with real screens; added `App/RouteDestination.swift`.

## Interview Notes

- **Q: Why did the test process hang even though tests passed?**
  A: An unstructured `Task` observing connectivity inside an `AsyncStream` builder wasn't cancelled when its consumer was, leaking a live task that kept the host process alive. Switching to a structured `async let` loop tied to the view's task fixed it.
- **Q: How is drag-reorder persisted?**
  A: The view applies SwiftUI's `move(fromOffsets:toOffset:)` to compute the new order, then hands the ordered stop ids to the view model, which persists them via the repository — keeping SwiftUI APIs out of the view model.
- **Q: Why can you only make an itinerary for some cities?**
  A: Itineraries are built from saved places, so `availableCities` is derived from the saved set — an offline-first constraint made explicit in the UI.
- **Q: Does clearing the cache lose saved places?**
  A: No. Clear-cache deletes cached cities and unsaved places but detaches and preserves saved places, so they remain available offline — the Sync Center counts show this directly.

## Learning Checklist

- ✅ Editable `List` (reorder, swipe, sections)
- ✅ Sheets, `Form`, `Picker`, confirmation dialog
- ✅ Structured concurrency for multi-stream observation (and why it beats detached tasks)
- ✅ Manual sync + cache-clear driving the store, surfaced in a dashboard
- ✅ Session activity logging
- ✅ Deterministic view-model tests via explicit configuration
- □ Settings + documentation + CI (Phase 6)

## Future Improvements

- Persist a proper sync log to SwiftData (currently session-only).
- Multiple itineraries per city with dates/day grouping.
- Undo for destructive actions (remove stop, clear cache).
- Background auto-sync honoring the `autoSync` setting (Phase 6 + `BGTaskScheduler`).

## Build & Test Status

✅ `xcodebuild build` succeeds. ✅ `xcodebuild test` — 49/49 passing across 10 suites, process exits cleanly. ✅ Verified in the simulator: Sync Center (status, counts, Sync Now loading all 20 places, activity log, last-sync time) and the Itinerary screen (empty-state + create CTA).
