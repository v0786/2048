# Privacy disclosure preparation — not submitted

| Data | Developer game code | Third-party services to review |
|---|---|---|
| Board, scores, achievements, settings | Local storage only | Platform backups may apply |
| Device / advertising identifiers | Not read directly | Google Mobile Ads may collect for advertising/fraud prevention |
| Approximate location / IP | Not read directly | Ad network may derive location from IP |
| Ad interactions and diagnostics | No custom analytics | Ad SDK operational and advertising processing |
| Purchase history / transaction tokens | Store entitlement processing | Apple / Google billing and selected verifier |
| Financial/card details | Not received by app code | Managed by platform store |

Owner must answer Google Play Data Safety and Apple App Privacy from the configured SDK data-use documentation, not from a generic “no data collected” claim. Determine collection/sharing, purposes, optionality, linked-to-identity, tracking, retention/deletion and encryption-in-transit separately. No forms have been submitted. ATT is not implemented; no IDFA request exists in application code. Decide whether actual ad processing meets Apple's tracking definition and implement authorization before permitting tracking.

Age questionnaire preparation: puzzle content, no violence, gambling, chat or user-generated content; advertisements and in-app purchase present. Store assigns the rating. Confirm target audience and ad content rating in AdMob before production.
