# Learning Notes

A tour of the iOS/Swift concepts this project demonstrates, with where to find each.

## SwiftData
- `@Model`, `@Attribute(.unique)`, `@Relationship(deleteRule:inverse:)` — `Core/Persistence/Entities.swift`.
- `ModelContainer` (on-disk + in-memory) — `PersistenceController`.
- `FetchDescriptor` + `#Predicate`, `fetchCount` — the `*Store` types.
- Gotcha: `description` clashes with `NSObject.description` → use `summary`.
- Gotcha: batch delete can't nullify a mandatory inverse → delete per-object.
- SwiftData → Core Data mapping — `docs/DATA_MODEL.md`.

## Observation & state
- `@Observable` view models exposing read-only `state` — every `Feature/*ViewModel`.
- SwiftUI `@Environment` injection of the composition root — `AppEnvironment`.
- `.preferredColorScheme` driven by an observed setting — `RootView`.

## Concurrency (Swift 6, strict)
- `AsyncStream` as an observation primitive (snapshot-on-subscribe + re-emit) — `makeObservedStream`.
- Multi-consumer broadcast with a lock + `@unchecked Sendable` — `AsyncValueBroadcaster`.
- `nonisolated` value types & services vs `@MainActor` stores/VMs.
- **Structured concurrency for observation**: `async let` loops tied to a view's `.task` (and why an unstructured `Task` leaked) — `docs/SYNC_STRATEGY.md`, `PHASE_5_SUMMARY.md`.
- Deterministic time via an injected `DateProvider`.

## Networking (fake, swappable)
- Protocol service + bundled JSON + simulated delay + error/offline toggles — `FakeTravelService`.
- Decorator pattern for connectivity — `ConnectivityAwareTravelService`.
- `NWPathMonitor`-backed real monitor — `RealNetworkMonitor`.

## SwiftUI
- `NavigationStack` + type-safe `Route` enum + `navigationDestination` — `Core/Navigation`, `RouteDestination`.
- `.searchable`, `.refreshable`, `AsyncImage` phases — Explore/Places.
- Editable `List`: `onMove`, `swipeActions`, `EditButton`, sections — Itinerary/Saved.
- `Form`, `Picker`, `Toggle`, `.confirmationDialog`, sheets — Settings/Sync Center.
- Design tokens for consistent styling + Dynamic Type — `Theme`.

## Architecture
- Layered MVVM + UseCase + Repository; DTO/entity/domain separation with mappers.
- Single source of truth; unidirectional data flow — `docs/ARCHITECTURE.md`.

## Testing
- Swift Testing with protocol fakes + in-memory container; polling helper for async state — `docs/TESTING.md`.
