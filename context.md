# 2048 project context

Date: 30 November 2026. Owner: v0786. Repository: v0786/2048. Working branch: flutter-mobile. Preserve main.

Primary app: Flutter/Dart in flutter/, product identity Lumen Tiles · 2048. Android/iOS native projects exist. Local SharedPreferences data, no backend/account. Classic 4×4 default; Mini 3×3, Advanced 5×5, Expert 6×6, UTC deterministic daily. Separate original Ember browser companion in preview/index.html, verified with the OpenGame local service and independently in a headless browser.

The branch received other native implementation commits while this turn was running. Those changes were reconciled and retained. Companion work and narrow purchase/animation fixes were committed through GitHub's contents API to avoid overwriting concurrent branch updates. The original main branch was not changed. Default branch switching was not available through the exposed authenticated tools; default remained main at last inspection.

Native app checks: static analyzer clean, 45 tests pass with concurrency=1, one screenshot-render test passes. OpenGame preview checks pass. Native integration, actual Android/iOS device behavior, live ad sandbox and store purchases remain unverified. Local Android builds stop when Gradle daemons terminate; observed Actions jobs fail before steps execute. Public check annotations explicitly identify an account billing lock (captured in docs/ci-blocker-evidence.json). No verified APK/AAB or iOS build artifact exists from this work.

Purchases use an injected verifier boundary. Production verifier/store products are not configured; checkout stays disabled. Do not acknowledge unverified transactions or accept non-empty mock receipt text as real validation. Ad IDs are official sample units and UMP gates requests.

Continue with the precise remaining checklist in ROADMAP.md. Do not claim store readiness until executed evidence satisfies PUBLISHING.md and the owner approves submission.

## Authentication update

User requested Google/Facebook-only authentication and policies matched to it. Supabase Auth client integration, login gate, account-local progress, sign-out, legal screens and a caller-scoped deletion function were added. No dedicated game auth project exists in connected projects, and other projects were untouched. Live OAuth and deletion remain blocked on project/provider configuration. See AUTH_SETUP.md.
