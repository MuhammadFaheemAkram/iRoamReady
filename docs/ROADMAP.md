# Roadmap

RoamReady was built in six strict phases, each a single commit.

## Shipped

- ✅ **Phase 1 — Foundation**: project config (iOS 17, Swift 6), folder structure, design-system base, `AppEnvironment`, `Route`/`Router`, five-tab shell.
- ✅ **Phase 2 — Core Data + Offline Foundation**: domain models, DTOs, SwiftData `@Model` entities + `SyncMetadata`, mappers, stores, fake service, network monitor, cache policy, repositories, DI, seed, DAO/store tests.
- ✅ **Phase 3 — Explore + City Details**: observe cities from the store, refresh into the store, search, sync/offline/stale banners, loading/empty/error preserving cache.
- ✅ **Phase 4 — Places + Saved Places**: observe places, category filter + search, save/unsave, fully-offline Saved screen grouped by city.
- ✅ **Phase 5 — Itinerary + Sync Center**: offline itinerary CRUD (add/remove/visit/reorder), Sync Center (state, manual sync, clear cache, activity log, demo connectivity toggle).
- ✅ **Phase 6 — Settings + Docs + CI**: appearance/auto-sync/cache-expiration settings, reset demo data, full docs, GitHub templates, CI.

## Future

- **Background sync** with `BGTaskScheduler`, honoring the `autoSync` setting.
- **Real backend**: swap `FakeTravelService` for a `URLSession` client (no caller changes). Add server timestamps / versioning for multi-device conflict handling.
- **Richer offline**: pre-download images for saved places; queue outbound changes when offline.
- **Itinerary**: dates/day grouping, multiple itineraries per city, share/export.
- **Persisted sync log** (currently session-only) in SwiftData.
- **Undo** for destructive actions (remove saved place, clear cache).
- **Accessibility & localization** passes; snapshot tests; SwiftLint config.
