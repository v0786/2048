# Monetization configuration

The Flutter app imports official `google_mobile_ads` and `in_app_purchase` packages. Development ad IDs are Google's sample units. No invented production credentials are present.

- UMP refreshes consent at launch; ads load only after `canRequestAds` permits them.
- Banner sits below gameplay controls with spacing, and load failure hides it.
- Interstitials require at least three completed games and three minutes since the previous display; they are requested at the completed-game boundary.
- Optional rewarded ads grant one undo or a one-time second chance only from the SDK earned-reward callback. Reward delivery is idempotent.
- Product ID: `lumen_remove_ads`, a non-consumable one-time purchase. Suggested India price ₹99; actual price must be configured in both stores and is displayed from store metadata.
- Pending/cancelled/failed/unverified purchases never grant entitlement. Only the transaction that passes verification can be acknowledged. SharedPreferences is not a purchase entitlement source.

## Release blocker

The current app does not supply a production `PurchaseVerifier`, so checkout is intentionally disabled. `IAP_SANDBOX` alone does not validate a receipt. Do not turn arbitrary non-empty receipt data into entitlement. Connect a reviewed native/store verifier or an owner-approved verification service before selling. With the requested no-backend design, document and accept the limits of local verification, including Android refund/revocation handling. Store secrets must never ship in the app.

Run Play licence-tester transactions and Apple StoreKit/sandbox purchase, restore, cancellation, pending, failure, refund/revocation and reinstall scenarios on actual store-configured builds. These have not been executed here. Unit tests exercise the entitlement boundary with injected verifiers; they are not live store sandbox evidence.

Configure real AdMob app IDs and units, privacy messages, regional consent requirements and final audience classification before release. Current requests are non-personalized. This build does not request cross-app tracking permission; if release behavior changes to tracking, implement ATT before accessing tracking data. Final SDK data collection and store privacy forms need owner review.

References: https://developers.google.com/admob/flutter/privacy ; https://developers.google.com/admob/flutter/rewarded ; https://pub.dev/packages/in_app_purchase ; https://developer.android.com/google/play/billing/security
