# Phase 6 — Settings + Documentation + CI

## Phase Goal

Finish the app: give the user control over appearance, sync, and their data via a `@AppStorage`-backed Settings screen, then turn the repo into a genuine learning resource with a complete documentation set and working CI. This phase makes the offline-first story legible to a reader who never opens Xcode.

## What Was Implemented

- **Settings use cases**: `ObserveSettingsUseCase`, `UpdateThemeUseCase`, `UpdateAutoSyncUseCase`, `UpdateCacheExpirationUseCase`, `ResetDemoDataUseCase`.
- **Settings feature**: `SettingsState`, `SettingsViewModel`, `SettingsView` — appearance (System/Light/Dark), auto-sync toggle, cache-expiration picker, Clear Cache, Reset Demo Data, and an About section. All backed by the `@AppStorage` settings store.
- **App-wide theme**: `RootView` observes the appearance setting and applies `.preferredColorScheme`; `AppTheme+ColorScheme` maps the domain theme to SwiftUI (keeping the domain SwiftUI-free).
- **Reset demo data**: `SyncRepository.resetDemoData()` wipes everything (including saved places and itineraries) and re-seeds; new store methods `PlaceStore.deleteAll`, `ItineraryStore.deleteAll`, `SyncMetadataStore.reset`.
- **Documentation**: offline-first deep-dives (`OFFLINE_FIRST`, `SYNC_STRATEGY`, `CACHE_POLICY`, `DATA_MODEL`), project docs (`ARCHITECTURE`, `TESTING`, `LEARNING_NOTES`, `INTERVIEW_NOTES`, `ROADMAP`, `SCREENSHOTS`), community files (`CONTRIBUTING`, `CODE_OF_CONDUCT`, `SECURITY`, `CHANGELOG`), and a finalized README.
- **CI & templates**: `.github/workflows/ios-ci.yml` (build + test on a simulator, optional SwiftLint), issue templates, and a PR template with an offline-first checklist.
- **Tests**: Settings view-model tests (observe/update, reset-demo-data, label formatting). 52 total, all passing.

## iOS / Swift Concepts Demonstrated

- **`@AppStorage`-style preferences behind a store** — views never read `UserDefaults` directly; they observe `AppSettings`.
- **`Form` + `Picker` (segmented & menu) + `Toggle` + `.confirmationDialog`** for a native settings UI.
- **App-wide appearance** via `.preferredColorScheme` driven by observed state.
- **Keeping SwiftUI out of the domain** — the `AppTheme → ColorScheme` mapping lives in the App layer.
- **A destructive, async workflow** (reset: wipe → re-seed) surfaced with progress + error handling.

## Data Flow (Phase 6)

```
Settings change:
  SettingsView (Picker/Toggle) → SettingsViewModel.set… → Update…UseCase
    → SettingsRepository → SettingsStore (UserDefaults write) → settingsStream re-emits
  → SettingsView updates AND RootView.preferredColorScheme follows

Reset demo data:
  SettingsView → SettingsViewModel.resetDemoData → ResetDemoDataUseCase
    → SyncRepository.resetDemoData → wipe stores + reset metadata → syncAll (re-seed)
    → PersistenceObserver → every screen re-emits from the fresh store
```

## Offline-First Concepts Demonstrated

- **The user controls the cache policy.** Cache-expiration is a setting; changing it re-interprets `lastUpdated` at read time (no data rewrite), immediately affecting fresh/stale/expired labeling.
- **Two tiers of "delete".** Clear Cache preserves saved places (offline essentials); Reset Demo Data is the only path that removes them — made explicit in the UI and footers.
- **Settings persist offline.** Preferences live in `UserDefaults`, so appearance/sync/expiration survive relaunches with no network.
- **Reset re-exercises the seed path.** It re-seeds through the same refresh-into-store flow used everywhere else, keeping the offline-first invariant even on a full reset.

## Important Files Added

| Path | Purpose |
|---|---|
| `Domain/UseCase/SettingsUseCases.swift` | Settings + reset use cases. |
| `Feature/Settings/SettingsViewModel.swift`, `SettingsView.swift` | Settings screen. |
| `App/AppTheme+ColorScheme.swift` | Domain theme → SwiftUI mapping. |
| `docs/OFFLINE_FIRST.md`, `SYNC_STRATEGY.md`, `CACHE_POLICY.md`, `DATA_MODEL.md` | Offline-first deep-dives. |
| `docs/ARCHITECTURE.md`, `TESTING.md`, `LEARNING_NOTES.md`, `INTERVIEW_NOTES.md`, `ROADMAP.md`, `SCREENSHOTS.md` | Project docs. |
| `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `CHANGELOG.md` | Community files. |
| `.github/workflows/ios-ci.yml`, `.github/ISSUE_TEMPLATE/*`, `.github/PULL_REQUEST_TEMPLATE.md` | CI & templates. |
| `RoamReadyTests/SettingsViewModelTests.swift` | Phase 6 tests. |

## Folder Structure Changes

Populated `Feature/Settings/`; added `App/AppTheme+ColorScheme.swift`, the full `docs/*` set, root community files, and `.github/*`.

## Interview Notes

- **Q: How does appearance apply app-wide?**
  A: `RootView` observes the settings stream and sets `.preferredColorScheme`. The domain `AppTheme` maps to `ColorScheme?` in an App-layer extension so the domain has no SwiftUI dependency.
- **Q: Why two different "delete" actions?**
  A: Clear Cache is routine and preserves saved places (the offline essentials); Reset Demo Data is a full wipe-and-reseed, the only action that removes saved data — made explicit so it's never a surprise.
- **Q: How do you keep preferences out of views?**
  A: Views observe `AppSettings` through `SettingsRepository`; only `SettingsStore` touches `UserDefaults`, so storage is swappable and testable (tests inject a private suite).
- **Q: What does CI do?**
  A: On push/PR it builds-for-testing and runs the Swift Testing suite on a simulator picked dynamically from the runner, with an optional SwiftLint job.

## Learning Checklist

- ✅ `@AppStorage`/`UserDefaults` behind a settings store
- ✅ `Form`, `Picker`, `Toggle`, confirmation dialogs
- ✅ App-wide appearance via observed state
- ✅ Async destructive workflow with progress + error handling
- ✅ Full open-source doc set + CI
- ✅ Keep the domain free of SwiftUI

## Future Improvements

- `BGTaskScheduler` background sync honoring `autoSync`.
- Persisted (not session-only) sync log.
- Snapshot tests + a SwiftLint config wired into CI.
- Localization and a deeper accessibility pass.

## Build & Test Status

✅ `xcodebuild build` succeeds. ✅ `xcodebuild test` — 52/52 passing across 11 suites, clean exit. ✅ Verified in the simulator: Settings renders; switching to Dark applies app-wide instantly and persists.

---

## 🎉 Project Complete

All six phases are shipped. RoamReady is a runnable, tested, documented showcase of offline-first iOS architecture: **the UI observes SwiftData as the single source of truth, and the network only ever writes into it.**
