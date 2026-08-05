# Sync Strategy

RoamReady uses a **write-through, manual + opportunistic** sync model. Sync never blocks the UI; it updates the local store, which the UI observes.

## Principles

1. **Write-through**: remote responses are written into SwiftData; the store re-emits and the UI updates. Callers never receive service results directly.
2. **Non-blocking**: reads always come from cache. Sync happens in the background (pull-to-refresh, manual sync, on-appear refresh).
3. **Non-destructive**: a failed sync leaves cached data intact and records the failure.
4. **Observable**: sync progress, history, and outcomes are surfaced in the Sync Center from persisted `SyncMetadata` and live connectivity.

## Sync triggers

| Trigger | Scope | Where |
|---|---|---|
| Pull-to-refresh | Cities (Explore) / places (Places) | `refresh()` on the screen's view model |
| On-appear refresh | A city's places | `CityDetailViewModel` / `PlacesViewModel` first appearance |
| Manual "Sync Now" | All cities + all their places | `SyncCenterViewModel.syncNow()` → `SyncAllUseCase` |
| First-launch seed | All cities + places | `DemoDataSeeder` (runs a real refresh) |
| Reset demo data | Full wipe + re-seed | `SyncRepository.resetDemoData()` |

> Auto-sync is exposed as a setting (`AppSettings.autoSyncEnabled`). Scheduling background syncs with `BGTaskScheduler` is a documented future step (see `ROADMAP.md`).

## `syncAll` sequence

```
setSyncing(true) → notify (UI shows "Syncing…")
try:
  refreshCities()                     // remote → SwiftData
  for each cached city: refreshPlaces // remote → SwiftData
  recordSuccess(now)                  // SyncMetadata
catch:
  recordFailure(now)                  // SyncMetadata
  rethrow
finally:
  setSyncing(false) → notify
```

Each write commits and calls `PersistenceObserver.notifyChange()`, so observing screens update incrementally as the sync progresses.

## Sync metadata

`SyncMetadata` is a single SwiftData row storing `lastSuccessfulSync` and `lastFailedSync`. Persisting it in SwiftData (rather than `UserDefaults`) keeps sync history alongside the data it describes and lets the Sync Center observe it as part of the store.

## Connectivity

The Sync Center's demo toggle flips the shared `NetworkMonitor`. `ConnectivityAwareTravelService` short-circuits requests with `AppError.offline` when offline, so:

- **Online sync** → data refreshes, `lastSuccessfulSync` updates.
- **Offline sync** → fails fast, `lastFailedSync` updates, cached data untouched, error logged in the activity list.

View models observe connectivity via `ObserveConnectivityUseCase` in a structured `async let` loop (cancelled with the view's task) so status updates immediately without leaking tasks.

## Conflict handling

The demo has a single-writer model (the device), so there are no merge conflicts. Upserts are last-write-wins keyed by `id`, and `isSaved` (user-owned) is deliberately never overwritten by a refresh. A real multi-device backend would add server timestamps / version vectors here.
