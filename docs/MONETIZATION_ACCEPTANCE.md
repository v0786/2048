# Monetization

## Implemented

Official `google_mobile_ads` and `in_app_purchase` packages. Google sample application/unit IDs are used for both platforms; no production credentials were invented. Adaptive banners live below controls with a 32-point buffer. Interstitials are eligible after three completed games and a three-minute cooldown, only after the game-over dialog. Load/show failures must leave gameplay available. Ads use non-personalized requests.

Reward videos optionally add one undo or clear the smallest tile once after game over. RewardGate grants at most once, only from onUserEarnedReward. All themes are freely available; cosmetic rewards are not sold.

UMP updates consent each launch. No ads are requested before canRequestAds. Settings exposes privacy options; errors disable ads. Configure actual messages in AdMob. No IDFA access or ATT request is implemented; do not enable cross-app tracking without adding the proper ATT authorization flow and disclosures. Non-personalized ads alone do not prove legal non-tracking: review actual SDK behavior and store settings before release.

## Purchase boundary

Product ID: `lumen_remove_ads`, non-consumable. Store price is displayed dynamically. Suggested India price ₹99 must be configured independently in Google Play Console and App Store Connect. Restore uses the same store account. Pending, cancelled, failed, restored and purchased events have explicit states. Successful verification grants ad removal before completion. A verifier outage keeps transactions uncompleted for retry; monitor completion within store deadlines.

Production checkout is disabled until a `PurchaseVerifier` is supplied. SharedPreferences is never treated as proof of purchase. Supply native store-backed verification (e.g. verified StoreKit 2 transactions and Android signature validation/reconciliation) or an owner-approved verification service. No verification server, key or signing certificate was invented. This is an outstanding release requirement, not a completed production entitlement solution.

Sandbox testing still requires a real injected verifier and configured store test accounts/products. Receipt presence alone never grants or acknowledges entitlement. No sandbox transaction has been executed here.

## Acceptance matrix

Run on real devices: UMP required/not-required/error, privacy changes, no fill, offline, dismissed rewarded video (no reward), earned reward once, show failure, rotate banner, pending/cancel/error/purchase/restore/revocation, backgrounding, and remove-ads suppressing banner/interstitial. Automated tests cover application policies and injected verification, not SDK server behavior.
