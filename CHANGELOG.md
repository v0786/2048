# Changelog

## 1.0.0 development candidate — 2026-11-30

- Added variable board modes, seeded daily games, undo/second-chance engine and saved sessions.
- Added Lumen mobile screens, themes, statistics, local milestones and animations.
- Added official consent-gated ad and native purchase lifecycle boundaries, Android/iOS projects, and CI definitions.
- Added Ember OpenGame companion preview and browser verification.
- Fixed per-move animation restart and daily session date display.
- Fixed vertical board swipes competing with page scrolling and resume after lifecycle interruptions.
- Added session isolation, undo-budget and completion-count regression tests.
- Hardened acknowledgement so only a verified transaction is acknowledged; arbitrary sandbox receipt text cannot grant entitlement.
- Prepared publishing documentation, legal drafts, original assets and review screenshots.

Not released to production stores. Native binaries, signing, store sandbox and real-device checks remain open.

## Social-auth implementation — 2026-11-30

Added Google/Facebook OAuth adapter and login gate, Terms acceptance, account-local storage, sign-out, caller-scoped deletion function, public policy pages and auth widget tests. Live provider setup and deletion deployment are not configured or verified.
