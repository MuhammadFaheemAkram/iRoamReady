# Contributing to RoamReady

Thanks for your interest! RoamReady is a portfolio-quality showcase of an offline-first iOS architecture, so contributions should preserve that architecture.

## Getting started

1. Open `RoamReady.xcodeproj` in Xcode 16+.
2. Build & run on an iOS 17+ simulator.
3. Run the tests: `⌘U`, or
   ```bash
   xcodebuild test -project RoamReady.xcodeproj -scheme RoamReady \
     -destination 'platform=iOS Simulator,name=iPhone 17'
   ```

## Ground rules

- **Keep it offline-first.** The UI reads from SwiftData; the network only writes into it. Don't render a screen directly from a service response. See `docs/OFFLINE_FIRST.md`.
- **Respect the layers.** View → ViewModel → UseCase → Repository → data source. Keep DTO/entity/domain separate with mappers.
- **Model all states.** loading / success / empty / error, plus stale / offline where relevant.
- **Concurrency.** UI-facing types `@MainActor`; shared value types `nonisolated Sendable`; prefer structured concurrency for observation.
- **Add tests** for new logic (Swift Testing + in-memory container). See `docs/TESTING.md`.

## Commits & PRs

- Conventional Commits: `type(scope): message` (e.g. `feat(places): add rating filter`).
- Fill in the PR template, including the offline-first checklist.
- Keep PRs focused; update docs when behavior changes.

## Style

- Match the surrounding code: comment density, naming, and idioms.
- Comments explain *architecture decisions*, not obvious code.
- Use the design system (`Theme`, shared components) rather than ad-hoc styling.
