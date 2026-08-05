# Phase 4 — Places + Saved Places

## Phase Goal

Extend the offline-first experience from cities down to individual places, and deliver the feature that most directly demonstrates the architecture's payoff: a **Saved** screen that works with zero connectivity. This phase adds browsing, filtering, searching, and — most importantly — the save/unsave action whose effect must propagate through SwiftData to every screen observing it.

## What Was Implemented

- **Use cases**: `SavePlaceUseCase`, `UnsavePlaceUseCase`, `FilterPlacesUseCase`, `SearchPlacesUseCase`, `ObserveSavedPlacesUseCase`, `RemoveSavedPlaceUseCase`, `GroupSavedPlacesUseCase` (+ `SavedCityGroup`).
- **Design-system components**: `PlaceCard` (with bookmark toggle + "Available offline" indicator) and `CategoryFilterChips`.
- **Places feature**: `PlacesState`, `PlacesViewModel` (observe places, category + search filtering, refresh, save/unsave), `PlacesView` (chips, searchable, card list, states).
- **Saved feature**: `SavedState`, `SavedViewModel` (observe + group saved places, remove), `SavedView` (grouped `List` with swipe-to-remove and links to city detail).
- **Navigation**: `ExploreTab` now routes `Route.places` → `PlacesView`; `SavedTab` hosts `SavedView` and routes both `.cityDetail` and `.places`.
- **Tests**: filtering/search/grouping use cases + Places/Saved view models (show, filter, search, save→saved propagation, remove). 43 total, all passing.

## iOS / Swift Concepts Demonstrated

- **Local writes that fan out through the store**: `toggleSave` writes `isSaved` to SwiftData; the shared `PersistenceObserver` makes every observing stream (Places *and* Saved) re-emit — no manual cross-screen messaging.
- **Deriving multiple filtered views from one source array** (`allPlaces` → category → search) while keeping the observed source intact.
- **`List` idioms**: `Section` grouping, `swipeActions`, and `NavigationLink(value:)` rows.
- **Binding a component to optional state** (`CategoryFilterChips` where `nil` = "All").
- **Reusing a screen across navigation stacks** (City Detail / Places reachable from both Explore and Saved).

## Data Flow (Phase 4)

```
Places save/unsave:
  PlacesView (bookmark tap) → PlacesViewModel.toggleSave
    → Save/UnsavePlaceUseCase → PlaceRepository.setSaved → SwiftData write
    → PersistenceObserver.notifyChange
    → observePlaces re-emits (bookmark updates) AND observeSavedPlaces re-emits (Saved tab updates)

Saved (fully offline):
  SavedView (.task) → SavedViewModel.observe
    → ObserveSavedPlacesUseCase → SavedPlaceRepository.observeSavedPlaces → SwiftData
    → GroupSavedPlacesUseCase → grouped-by-city sections   (no network involved)
```

## Offline-First Concepts Demonstrated

- **Saved is 100% offline.** `SavedViewModel` never references the service or connectivity for its data — reads and removals go straight to SwiftData. Verified in the simulator: a place saved on Places appears instantly in Saved.
- **User-owned state is durable.** `isSaved` is preserved across refreshes (Phase 2 mapper rule) and protected from the cache-clear cascade (Phase 2), so saved places survive both a re-sync and a cache purge.
- **Single source of truth across screens.** Saving on Places updates the bookmark there *and* the Saved tab from the same store emission — proven by the `saveShowsInSaved` test asserting both sides.
- **Places degrade gracefully offline.** Cached places render immediately; refresh is best-effort and never clears the list; the offline banner explains the state.
- **Freshness-independent availability.** The "Available offline" indicator on saved places makes the offline guarantee visible to the user.

## Important Files Added

| Path | Purpose |
|---|---|
| `Domain/UseCase/SavedPlaceUseCases.swift` | Observe/remove/group saved places (+ `SavedCityGroup`). |
| `Domain/UseCase/PlaceUseCases.swift` (extended) | Save/unsave/filter/search use cases. |
| `Core/DesignSystem/Components/PlaceCard.swift` | Place cell with bookmark toggle + offline badge. |
| `Core/DesignSystem/Components/CategoryFilterChips.swift` | Selectable category chips. |
| `Feature/Places/PlacesViewModel.swift`, `PlacesView.swift` | Places screen. |
| `Feature/Saved/SavedViewModel.swift`, `SavedView.swift` | Saved screen. |
| `RoamReadyTests/PlaceUseCaseTests.swift`, `PlacesViewModelTests.swift` | Phase 4 tests. |

## Important Types Added

| Type | Kind | Responsibility | Layer & why |
|---|---|---|---|
| `PlacesViewModel` / `SavedViewModel` | `@Observable @MainActor` class | Screen state + intents | Feature — UI logic only. |
| `PlacesState` / `SavedState` | struct | Renderable snapshots | Feature — `Equatable` values. |
| `SavedCityGroup` | struct | A city's saved places | Domain — grouping result shared by VM + view. |
| `FilterPlacesUseCase` / `SearchPlacesUseCase` / `GroupSavedPlacesUseCase` | `nonisolated` struct | Pure transforms | Domain — trivially testable. |
| `PlaceCard` / `CategoryFilterChips` | `View` structs | Reusable UI | Core/DesignSystem. |

## Folder Structure Changes

Added `Feature/Places/` and populated `Feature/Saved/` with the real screen (view + view model).

## Interview Notes

- **Q: When a user saves a place on the Places screen, how does the Saved tab find out?**
  A: It doesn't need to be told. The save writes to SwiftData and notifies the shared observer; the Saved screen's observed stream re-fetches and re-emits. Both screens read the same source of truth.
- **Q: Why keep `allPlaces` separate from `state.places`?**
  A: `allPlaces` is the observed truth; `state.places` is the derived view after category + search filtering. Keeping them separate means a new store emission or a filter change both recompute from the same base without losing data.
- **Q: How does the Saved screen work with no network?**
  A: Its data comes only from SwiftData, and `isSaved` places are never deleted by refresh or cache-clear, so the screen is fully functional offline.
- **Q: Why `List` for Saved but a `ScrollView` for Places?**
  A: Saved needs sectioned grouping and swipe-to-delete (native `List` features); Places is a feed of rich cards where a `LazyVStack` gives more layout control.

## Learning Checklist

- ✅ Toggle persistent state and observe it propagate across screens
- ✅ Category + text filtering derived from an observed source
- ✅ Grouped `List` with sections and swipe actions
- ✅ Fully-offline screen backed solely by SwiftData
- ✅ Reuse detail screens across multiple navigation stacks
- ✅ Test cross-screen save propagation
- □ Itinerary + Sync Center (Phase 5)

## Future Improvements

- Undo affordance after removing a saved place.
- Bulk actions (save all in a category; clear all saved).
- Sort/segment Saved by category as well as city.

## Build & Test Status

✅ `xcodebuild build` succeeds. ✅ `xcodebuild test` — 43/43 passing across 8 suites. ✅ Verified in the simulator: category chips + search on Places, bookmarking a place, and it appearing under its city in the fully-offline Saved tab.
