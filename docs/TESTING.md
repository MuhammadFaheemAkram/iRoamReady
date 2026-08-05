# Testing

RoamReady uses **Swift Testing** (`@Test`, `#expect`, `#require`, `@Suite`) with protocol-based fakes and an in-memory SwiftData container. 52 tests across 11 suites.

## Running

```bash
xcodebuild test -project RoamReady.xcodeproj -scheme RoamReady \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## What's covered

| Suite | Focus |
|---|---|
| Cache policy status calculation | fresh/stale/expired/empty transitions, clock-skew, boundaries |
| SwiftData stores | insert/read cities & places, save/unsave, itinerary CRUD, clear-cache flow |
| Repositories (offline-first flow) | refresh writes to store, live re-emission, save→saved propagation, sync-state counts, sync failure, clear-cache preserves saved |
| Fake travel service | bundled JSON decode, filter-by-city, offline/error toggles |
| Search cities / Place filtering & grouping | pure use-case logic |
| Explore & City Detail view models | cached success, refresh, offline, search, failed-refresh-preserves-cache, detail places |
| Places & Saved view models | show, category filter, search, save→saved, remove |
| Itinerary view models | full CRUD (create/add/visit/reorder/remove/delete), available-cities derivation |
| Sync Center view model | sync success, sync failure offline, clear-cache keeps saved, offline toggle |
| Settings view model | observe + update settings, reset-demo-data, label formatting |

## Test infrastructure

- **`TestWorld`** (`TestSupport.swift`) wires an in-memory `ModelContainer`, stores, a `StubTravelService`, a `MutableDateProvider`, and all repositories — a fresh, isolated source of truth per test.
- **`StubTravelService`** returns fixed DTOs or a chosen `AppError`.
- **`waitUntil(timeout:_:)`** polls a main-actor condition (bounded) so view-model tests await asynchronous state without fixed sleeps.
- View models expose a `configure(_:)` seam so tests can wire dependencies synchronously before invoking actions (avoiding a configuration race).

## Patterns

- **Deterministic time**: inject `MutableDateProvider` to assert exact cache-status transitions.
- **Integration-style view-model tests**: build an `AppEnvironment.preview()` (in-memory, zero-latency service), start `observe()` in a `Task`, and assert observed `state` — verifying the full observe/refresh loop.
- **Structured teardown**: every test cancels its observation task in `defer`; the run exits cleanly (no leaked tasks).

## Notes

- Unit tests are hosted by the app target so `Bundle.main` resolves the bundled JSON.
- Swift 6 strict concurrency applies to tests too; suites touching the store are `@MainActor`.
