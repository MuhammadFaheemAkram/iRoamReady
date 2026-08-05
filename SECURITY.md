# Security Policy

RoamReady is a demo/portfolio app. It ships no real backend, collects no personal data, and stores everything locally in an on-device SwiftData store. Its "network" is bundled JSON behind a fake service.

## Reporting a Vulnerability

If you find a security issue (for example in how local data is handled, or a dependency concern), please open a private report to the maintainer rather than a public issue. Include:

- A description of the issue and its impact
- Steps to reproduce
- Affected version (Settings → About)

We'll acknowledge the report and follow up with a fix or explanation.

## Scope notes

- No credentials, tokens, or payment data are handled by this app.
- Local data can be cleared in-app (Settings → Clear Cache / Reset Demo Data).
- A production successor would need transport security review once a real `URLSession` service replaces the fake.
