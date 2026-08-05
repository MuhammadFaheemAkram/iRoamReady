# Screenshots

Captured on an iPhone 17 simulator (iOS 26.5). The app is theme-aware — light and dark shown below.

## Core screens (light)

| Explore | City Detail | Places |
|:---:|:---:|:---:|
| <img src="screenshots/explore.png" width="240" alt="Explore — city list with cache chips and sync banner"> | <img src="screenshots/city-detail.png" width="240" alt="City Detail — hero, overview, travel tips, popular places"> | <img src="screenshots/places.png" width="240" alt="Places — category chips, place cards, bookmark, offline badge"> |
| Cities from the local store with **cache-status chips**, a last-synced banner, search, and pull-to-refresh. | Hero image, overview, travel tips, and a popular-places preview with **See all**. | Category filter chips, search, and per-place **save/unsave** with an "Available offline" badge. |

| Saved | Itinerary | Sync Center | Settings |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/saved.png" width="200" alt="Saved — grouped by city, offline badge"> | <img src="screenshots/itinerary.png" width="200" alt="Itinerary — ordered stops, one marked visited"> | <img src="screenshots/sync-center.png" width="200" alt="Sync Center — status, counts, sync now, activity log"> | <img src="screenshots/settings.png" width="200" alt="Settings — appearance, sync, data, about"> |
| Saved places **grouped by city**, fully offline; swipe to remove. | Trip stops with mark-visited, drag-reorder, and add-from-saved. | Connectivity, cache freshness, cached/saved counts, manual sync, and an activity log. | Appearance, auto-sync, cache expiration, and destructive data actions. |

## Dark mode

Appearance follows the Settings toggle (System / Light / Dark) app-wide.

| Explore (dark) | Settings (dark) |
|:---:|:---:|
| <img src="screenshots/explore-dark.png" width="240" alt="Explore in dark mode"> | <img src="screenshots/settings-dark.png" width="240" alt="Settings in dark mode"> |

## How to capture

1. Run on a simulator (e.g. iPhone 17).
2. `⌘S` in the Simulator, or:
   ```bash
   xcrun simctl io booted screenshot docs/screenshots/explore.png
   ```
3. Capture both light and dark (Settings → Appearance) for UI-heavy screens.
