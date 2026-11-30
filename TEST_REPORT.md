# Verification report — 30 November 2026

## Passed in this workspace

- Flutter 3.50.1 / Dart 3.14.0 toolchain installed and used.
- `dart format lib test integration_test tool`: completed.
- `flutter analyze`: no issues found after reconciliation and fixes.
- `flutter test --concurrency=1`: **45 tests passed** on the reconciled native source, including purchase-verification, session-isolation, undo-budget, vertical swipe and lifecycle regressions.
- `flutter test --update-goldens tool/capture_test.dart --concurrency=1`: one screenshot-render test passed. Phone home/gameplay and tablet light-theme widget renders generated and inspected visually.
- OpenGame Studio source build succeeded after increasing the Node heap to 4 GB.
- OpenGame game validation passed with no diagnostics or warnings. The companion uses its actual client code and self-tests; unused starter game logic was removed.
- OpenGame headless playtest: merge-once, deterministic stream, undo, game-over, valid state, active phase and 390×844 horizontal layout passed. No console errors or failed requests. Approximately 60 FPS callback pacing is a headless observation, not device/GPU certification.
- Independent browser test exercised Classic, Mini, Advanced, Expert and Daily modes, keyboard moves, undo, saved-state reload, themes, phone/tablet capture and no horizontal overflow.

Earlier isolated Ember Flutter work passed 62 tests and a web release build before reconciliation. Those numbers do not describe the final native Lumen source; the applicable final native count is 45.

## Blocked or not executed

- Android debug builds: SDK installed, but Gradle daemons disappeared in this workspace. First direct download attempt also needed Java proxy configuration. No APK was produced.
- Android release/AAB: no verified artifact. No owner signing configuration. CI requests an unsigned AAB; signed candidates require secrets.
- GitHub Actions run 46396920549: Android, iOS and integration jobs failed before any steps ran. For earlier run **46396515604**, the public GitHub check annotation explicitly states: **“The job was not started because your account is locked due to a billing issue.”** This was retrieved from `https://api.github.com/repos/v0786/2048/check-runs/141771797879/annotations`; the captured response is in `docs/ci-blocker-evidence.json`. No successful Actions build or artifact was observed.
- iOS compile/signing and real device testing: unavailable locally on Linux; macOS CI has not successfully started its build steps.
- Integration test source exists but has not run on an emulator/device here.
- Real AdMob sandbox callbacks, UMP geography/permission scenarios and store sandbox purchase/restore/refund flows were not executed. Unit mocks do not replace them.
- Real touch, airplane mode, lifecycle, audio quality, haptics, accessibility, low-end GPU/battery and device memory remain owner/device acceptance work.
- Full reconciled Flutter web compilation was attempted separately; until a succeeding result is recorded, the available live preview is the OpenGame/browser companion.

## Important fixes

Unverified transactions are no longer acknowledged, even when an earlier transaction granted entitlement. An arbitrary non-empty sandbox receipt cannot grant entitlement. Movement tweens are keyed by move so subsequent swipes animate. Daily gameplay displays the date tied to the saved session rather than a later wall-clock date. Widget screenshot tooling resolves the active Flutter SDK instead of a hard-coded path.

Flutter initially triggered an environment metadata probe and automatic review blocked it. Subsequent commands used `CI=true`, which the inspected SDK source short-circuits before that detector. No metadata access or credential read was used as a workaround.

## Final delivery additions

Formatting verification reported 13 files with no changes; static analysis reported no issues. Original icon and feature graphic, licence provenance, native signing instructions and privacy disclosure worksheet are committed. The original main branch and concurrent Ember preview work are preserved. `flutter-mobile` default-branch selection remains owner action because the connector lacks that setting and the browser is signed out. Native release compilation/signing and real store sandbox acceptance remain incomplete.

## Social authentication and legal update

The native app now has Google/Facebook OAuth adapters, a pre-login policy gate, local account separation, sign-out and account-deletion controls. New fake-backed tests cover policy access, disabled/unconfigured login, account data isolation, sign-out navigation and failed deletion preserving local data. No live OAuth provider project was configured, and the deletion Edge Function has not been deployed/executed. Public policy HTML and native policy content are generated from the same Markdown sources. Updated final test counts are recorded after the auth verification run.

Auth verification completed: **50 tests passed** with `flutter test --concurrency=1`; the dedicated login screenshot-render test also passed. Three public policy pages passed headless checks for unauthenticated access and no horizontal overflow at 390px. Live OAuth and the server deletion function remain unverified.
