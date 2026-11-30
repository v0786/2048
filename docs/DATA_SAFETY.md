# Privacy disclosure preparation — not submitted

| Data | Developer game code | Third-party services to review |
|---|---|---|
| Provider ID, email, name, profile URL | Supabase Auth for sign-in; only email/provider displayed | Google / Meta OAuth and Supabase account storage |
| Session/refresh tokens and security logs | Authentication SDK session persistence | Supabase / provider operations and configured retention |
| Board, scores, achievements, settings | Local storage only | Platform backups may apply |
| Device / advertising identifiers | Not read directly | Google Mobile Ads may collect for advertising/fraud prevention |
| Approximate location / IP | Not read directly | Ad network may derive location from IP |
| Ad interactions and diagnostics | No custom analytics | Ad SDK operational and advertising processing |
| Purchase history / transaction tokens | Store entitlement processing | Apple / Google billing and selected verifier |
| Financial/card details | Not received by app code | Managed by platform store |

Owner must answer Google Play Data Safety and Apple App Privacy from the configured SDK data-use documentation, not from a generic “no data collected” claim. Determine collection/sharing, purposes, optionality, linked-to-identity, tracking, retention/deletion and encryption-in-transit separately. No forms have been submitted. ATT is not implemented; no IDFA request exists in application code. Decide whether actual ad processing meets Apple's tracking definition and implement authorization before permitting tracking.

Age questionnaire preparation: puzzle content, no violence, gambling, chat or user-generated content; advertisements and in-app purchase present. Store assigns the rating. Confirm target audience and ad content rating in AdMob before production.

Social-auth release update: Account-enabled native builds collect identity information through Google/Facebook and Supabase. Review identity-linked data and account deletion separately; do not carry forward the former no-account disclosure. The browser companion remains a guest game. See AUTH_SETUP.md and DATA_DELETION.md.
