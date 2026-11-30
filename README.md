# Lumen Tiles · 2048

Flutter Android/iPhone puzzle game in `flutter/`, developed on `flutter-mobile`. The original browser game remains intact on `main` and at the root. A separate original Ember browser companion is in `preview/index.html`.

[Play the live browser companion](https://ember-2048-vaibhav.verdantimage8.chatgpt.site). It is a browser preview, not a native binary.

## Development

Install Flutter 3.50.1 and its platform toolchains. In `flutter/`:

```sh
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib test integration_test tool
flutter analyze
flutter test --concurrency=1
flutter build apk --debug
flutter build appbundle --release
```

iOS builds require macOS/Xcode. Unsigned AABs and simulator apps are not store-ready. Signed release candidates use the guarded GitHub workflow and owner secrets described in PUBLISHING.md. No production store publication is authorized yet.

## Architecture

- `lib/game.dart`: engine, moves, tile animation paths, snapshots, deterministic random stream and daily seed helpers.
- `lib/storage.dart`: serialized SharedPreferences writes and corrupt-save recovery.
- `lib/controller.dart`: mode sessions, undo budgets, achievements, statistics and preferences.
- `lib/main.dart`: responsive screens, light/dark/AMOLED themes, native feedback and lightweight Flutter animations.
- `lib/monetization.dart`: UMP-gated sample ads, frequency/reward boundaries and store lifecycle with injected purchase verification.
- `test/`: engine, storage, widget, monetization and verification regression tests.
- `integration_test/`: device-run integration scenario, not executed in this workspace.
- `.github/workflows/`: Android/iOS build verification, artifacts and guarded signed candidates.

Purchases remain disabled until a reviewed verifier and store products are configured. Mock verification tests are not real store sandbox tests. Gameplay runs locally; account-enabled builds require configured social sign-in.

See TEST_REPORT.md for executed checks and blockers, MONETIZATION.md for ad/purchase setup, PUBLISHING.md and STORE_LISTING.md for launch material, and PRIVACY_POLICY.md / TERMS.md for legal drafts. OPENGAME_PREVIEW.md documents the companion, its controls and verification boundaries. Current completion state is in ROADMAP.md.

Detailed architecture, local signing and privacy acceptance instructions are in [docs/NATIVE_BUILD_GUIDE.md](docs/NATIVE_BUILD_GUIDE.md), [docs/MONETIZATION_ACCEPTANCE.md](docs/MONETIZATION_ACCEPTANCE.md) and [docs/DATA_SAFETY.md](docs/DATA_SAFETY.md).

## Google / Facebook sign-in

Account-enabled native builds now require social sign-in and expose Privacy Policy, Terms & Conditions and data deletion before login. Authentication is unavailable until a dedicated Supabase project and provider setup are supplied. See [AUTH_SETUP.md](AUTH_SETUP.md). The browser companion remains a guest demo; its public policies are accessible from the footer.
