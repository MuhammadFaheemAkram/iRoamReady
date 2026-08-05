## Summary
What does this PR change and why?

## Related Issues
Closes #

## Changes
- 
- 

## Offline-First Checklist
- [ ] The UI still reads from SwiftData (the single source of truth) — no screen renders directly from a service response.
- [ ] Any new remote call writes into the store and lets the store re-emit.
- [ ] Errors are non-destructive (cached data is preserved on failure).
- [ ] Relevant states are handled: loading / success / empty / error / offline / stale.

## Testing
- [ ] `xcodebuild build` succeeds.
- [ ] `xcodebuild test` passes.
- [ ] Added/updated tests for the change.

## Screenshots
If there are UI changes, include before/after (light and dark).
