# Google and Facebook authentication

The account-enabled Flutter app uses Supabase Auth for OAuth, without a gameplay database or cloud save service. Google and Facebook are the only implemented sign-in choices. The standalone Ember browser demo remains a guest companion; the newly published policy pages are shared documentation, not proof that the demo now authenticates users.

## Completed source

- Provider OAuth via the official Supabase Flutter SDK; Google `openid email profile`, Facebook `email public_profile`.
- Provider-owned login pages; no game password entry, password registration, fake login or embedded client secrets.
- Privacy, Terms and deletion instructions accessible without login.
- Explicit Terms acceptance and local version record; restored accounts can review a newer version before playing.
- Auth state gates gameplay and resets the navigation stack on account change/sign-out.
- Account-prefixed local boards/settings/statistics prevent accidental cross-account progress display on shared devices. This is local UI/data separation, not protection from someone with device-file access.
- Sign-out and recent-sign-in account deletion controls.
- A delete-account Edge Function verifies the caller's access token, accepts no arbitrary user ID, revokes sessions and deletes only the caller's auth record. Service credentials exist only on the server.

## Essential activation configuration

No dedicated 2048 Supabase project was found among the connected projects. Other applications' projects were not reused or modified. No paid project, database migration, deployment or fake credential was created.

1. Select/create a dedicated auth project and enable Google and Facebook providers. Disable password/email, phone and anonymous registration if only these providers should be offered. Keep any email identity-confirmation/linking protections enabled; do not disable security checks to bypass an OAuth error.
2. Configure Google Cloud and Meta app credentials in the Supabase dashboard only. Their provider redirect URI is `https://<actual-project-ref>.supabase.co/auth/v1/callback`. Use the actual project reference, never the placeholder.
3. Allow `com.vaibhavsonkusare.puzzle2048://login-callback/` in Supabase redirect URLs. Android/iOS URL handling is included. For web use, set and allow the exact HTTPS `AUTH_WEB_REDIRECT` URL.
4. Build with `--dart-define=SUPABASE_URL=...` and `--dart-define=SUPABASE_PUBLISHABLE_KEY=...`. These are public client configuration. Never use a service-role key in the app. The app shows sign-in as unavailable when not configured.
5. Deploy `supabase/functions/delete-account` to that same project. Set `AUTH_WEB_ORIGIN` for the exact web origin if web clients use deletion. Keep `SUPABASE_SERVICE_ROLE_KEY` server-side. Recent sign-in is required within ten minutes. A valid auth account and this function must be verified before publishing the in-app deletion promise.
6. Configure the public policy URLs in Google/Meta consoles; supply legal developer identity and public support contact before public account-enabled launch. Meta can use the public deletion-instructions page. This endpoint is an authenticated in-app deletion endpoint, **not** a Facebook `signed_request` deletion callback; do not configure it as one.
7. Test real Google/Facebook success, denied email permission, cancellation, offline errors, cold-start deep links, session expiry, sign-out, account switching, renewed Terms acceptance, deletion and provider revocation on Android/iOS.

## iPhone submission decision

Apple guideline 4.8 requires an equivalent privacy-preserving login option for primary accounts using third-party social sign-in unless an exception applies. Google/Facebook-only is the implemented user request, but does not establish App Store eligibility. Review/add a qualifying option such as Sign in with Apple before iPhone submission. No Apple login or App Store compliance is claimed here.

## Verification boundaries

Unit/widget tests cover the client-side gate and local account separation using fakes. Actual OAuth, provider dashboards, Supabase deployment, deletion and signed Android/iOS deep links remain unverified until the project and provider credentials are configured. Account deletion is irreversible and must be tested on disposable test accounts.

## Published policy URLs

- Privacy: https://ember-2048-vaibhav.verdantimage8.chatgpt.site/privacy/
- Terms: https://ember-2048-vaibhav.verdantimage8.chatgpt.site/terms/
- Deletion instructions: https://ember-2048-vaibhav.verdantimage8.chatgpt.site/deletion/

These pages are publicly published and linked from the guest preview. They explicitly identify the current configuration limits. Finalize support/legal details before using them for production provider review.
