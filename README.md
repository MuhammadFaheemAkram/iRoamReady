# RoamReady 🧭

**An offline-first travel guide for iOS.** Browse cities and places, save them for offline access, and build a simple itinerary — all designed around one architectural principle: the UI reads from a **local database as the single source of truth**, and the network only ever writes into that database.

> Built with SwiftUI, SwiftData, `@Observable`, and async/await on iOS 17+ (Swift 6 language mode).

---

## Why Offline-First?

Travelers frequently lose connectivity — planes, subways, foreign SIMs, dead zones. RoamReady is built so that **every screen works from cached data**, and the network is treated as an *enhancement* that keeps the cache fresh, never as a prerequisite for showing content.

### The One Rule That Defines This App

```
UI observes SwiftData (local) through an AsyncStream.
The fake remote API NEVER drives the UI directly.
Remote → Repository → write to SwiftData → SwiftData emits → UI updates.
```

Never bypass the store. Every screen renders from the local database; refresh/sync writes into the database.

### Data-Flow Diagram

```
User opens screen
  → View collects state from @Observable ViewModel
  → ViewModel observes a UseCase
  → UseCase observes the Repository
  → Repository observes SwiftData (AsyncStream)
  → SwiftData emits cached data immediately  → UI shows cached data
User refreshes / auto-sync fires
  → Repository calls FakeTravelService
  → Repository writes response into SwiftData
  → SwiftData emits updated data  → UI updates automatically
```

---

## Features

- **Explore** — browse cities (works offline, shows "last synced"), search, pull to refresh.
- **City Detail** — overview, travel tips, popular places, offline availability.
- **Places** — browse places in a city, filter by category, save/unsave for offline use.
- **Saved Places** — fully offline, grouped by city.
- **Itinerary** — build a trip plan from saved places (reorder, mark visited), fully offline.
- **Sync Center** — online/offline status, last sync times, cached counts, cache freshness, manual sync, clear cache.
- **Settings** — appearance, auto-sync, cache expiration.

---

## Tech Stack

| Area | Choice |
|---|---|
| Language | Swift 6 (Swift 6 language mode, strict concurrency) |
| Min deployment | iOS 17.0 · Xcode 16+ |
| UI | SwiftUI |
| State / observation | Observation framework (`@Observable`) |
| Concurrency | async/await, `Task`, `AsyncStream` |
| Persistence | **SwiftData** (single source of truth) |
| Preferences | `@AppStorage` behind a settings store |
| Dependency injection | Protocol-based constructor injection + `AppEnvironment` composition root |
| Networking | Protocol service + bundled JSON + simulated delay (`FakeTravelService`) |
| Connectivity | `NetworkMonitor` abstraction (`NWPathMonitor`-backed real + fake toggle) |
| Navigation | `NavigationStack` + type-safe `Route` enum |
| Testing | Swift Testing (`@Test`, `#expect`) with protocol fakes |

---

## Architecture Summary

RoamReady uses a layered, unidirectional architecture:

- **View** (SwiftUI, mostly stateless) renders state and sends intents.
- **ViewModel** (`@Observable`, `@MainActor`) exposes read-only state.
- **UseCase** encodes a single unit of business logic.
- **Repository** (protocol) hides data sources: fake API, SwiftData, settings.
- **SwiftData** is the local single source of truth; it emits changes via `AsyncStream`.

DTO (Codable) ↔ persistence model (`@Model`) ↔ domain model (plain `struct`) are kept separate with mapper functions between them.

---

## Folder Structure

```
RoamReady/
├── App/            RoamReadyApp.swift, RootView.swift
├── Core/
│   ├── Common/         Result/AppError, Clock, RelativeTime, extensions
│   ├── DesignSystem/   Theme + reusable components
│   ├── Networking/     TravelService protocol, FakeTravelService, DTOs, JSON
│   ├── Persistence/    ModelContainer, @Model types (incl. SyncMetadata), stores
│   ├── Storage/        SettingsStore
│   ├── Sync/           SyncCoordinator, CachePolicy, CacheStatus, NetworkMonitor
│   └── Navigation/     Route enum, Router
├── Domain/
│   ├── Model/          City, Place, PlaceCategory, Itinerary, SyncState, CacheStatus
│   ├── Repository/     protocols
│   └── UseCase/
├── Data/               Mapper/, Repository/ implementations
├── Feature/            Explore/ CityDetail/ Places/ Saved/ Itinerary/ SyncCenter/ Settings/
└── DI/                 AppEnvironment.swift
```

> Folders are added as each phase needs them. The Xcode project uses a file-system-synchronized group, so files added on disk are compiled automatically.

---

## How to Run

1. Open `RoamReady.xcodeproj` in Xcode 16 or later.
2. Select an iOS 17+ simulator (e.g. iPhone 17).
3. Build & run (`⌘R`).

From the command line:

```bash
xcodebuild build -project RoamReady.xcodeproj -scheme RoamReady -destination 'platform=iOS Simulator,name=iPhone 17'
```

---

## How the Fake API / Demo Data Works

The app never talks to a real backend. A `TravelService` protocol is implemented by `FakeTravelService`, which decodes **bundled JSON**, simulates latency with `Task.sleep`, and offers toggles to simulate errors and an offline network. A `ConnectivityAwareTravelService` decorator ties the fake network toggle to real request failures. This is arranged so a real `URLSession` implementation could replace the fake with **no changes to callers**.

## How Local Persistence Works

SwiftData `@Model` types are the on-device source of truth. Repositories write API responses into SwiftData and expose reads as `AsyncStream`s (via a `PersistenceObserver` change bus), so the UI updates automatically whenever the store changes.

## SwiftData → Core Data Note

SwiftData is a modern Swift-native wrapper built **on top of Core Data**. Each `@Model` class corresponds to a Core Data `NSManagedObject` entity, the `ModelContainer` wraps an `NSPersistentContainer`, and the `ModelContext` maps to an `NSManagedObjectContext`. Choosing SwiftData gives us Core Data's proven storage engine with type-safe, declarative Swift APIs. A team needing fine-grained control (custom migrations, `NSFetchedResultsController`, complex predicates) could drop down to Core Data without changing the persistence *concept* used here.

---

## Testing

Swift Testing with protocol-based fakes and an in-memory `ModelContainer` — **52 tests across 11 suites**. Coverage includes cache-status calculation, refresh-writes-to-store, save/unsave, search/filter, sync-state calculation, clear-cache, settings updates, SwiftData CRUD, and ViewModel behavior. See [docs/TESTING.md](docs/TESTING.md).

---

## Documentation

**Offline-first deep-dives** — start here:
- [docs/OFFLINE_FIRST.md](docs/OFFLINE_FIRST.md) — the one rule, the read/write paths, how observation works.
- [docs/SYNC_STRATEGY.md](docs/SYNC_STRATEGY.md) — triggers, `syncAll` sequence, metadata, conflicts.
- [docs/CACHE_POLICY.md](docs/CACHE_POLICY.md) — fresh/stale/expired/empty and the freshness rule.
- [docs/DATA_MODEL.md](docs/DATA_MODEL.md) — DTO ↔ entity ↔ domain, entities, SwiftData→Core Data.

**Project**:
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), [docs/TESTING.md](docs/TESTING.md), [docs/LEARNING_NOTES.md](docs/LEARNING_NOTES.md), [docs/INTERVIEW_NOTES.md](docs/INTERVIEW_NOTES.md), [docs/ROADMAP.md](docs/ROADMAP.md).
- Per-phase learning summaries: [`docs/PHASE_1_SUMMARY.md`](docs/PHASE_1_SUMMARY.md) … [`docs/PHASE_6_SUMMARY.md`](docs/PHASE_6_SUMMARY.md).

---

## Screenshots

| Explore | City Detail | Places | Sync Center |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/explore.png" width="180" alt="Explore"> | <img src="docs/screenshots/city-detail.png" width="180" alt="City Detail"> | <img src="docs/screenshots/places.png" width="180" alt="Places"> | <img src="docs/screenshots/sync-center.png" width="180" alt="Sync Center"> |

See [docs/SCREENSHOTS.md](docs/SCREENSHOTS.md) for the full gallery (including Saved, Itinerary, Settings, and dark mode).

---

## Roadmap

Built in six strict phases: Foundation → Data/Offline foundation → Explore + City Detail → Places + Saved → Itinerary + Sync Center → Settings + Docs + CI. See `docs/ROADMAP.md`.

---

## License

MIT — see [LICENSE](LICENSE).
