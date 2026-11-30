# Data Deletion Instructions

Lumen Tiles · 2048. Updated 30 November 2026.

## Delete your game account

1. Open the account-enabled game and sign in with the Google or Facebook identity used for that game account. If deletion requests recent authentication, sign out and sign in again.
2. Open Settings → Your account → Delete account & local progress.
3. Review the confirmation and choose Delete account. Keep your internet connection available until a result is shown.
4. Successful deletion removes your Supabase game authentication account and its linked identity records. The app then removes this account's local game records from the current device and signs out. Other accounts' local records are retained.

If the service is unavailable, the app shows an error and does not claim deletion succeeded. If you cannot access your provider account, use the public support contact shown in the released app/policy. That support contact is not configured yet, so public account-enabled production launch remains blocked until it is provided.

## Remove provider access

Google: open your Google Account's third-party connections and remove this game's connection. Facebook: open Settings → Apps and websites, select this game and remove its access. Revocation prevents future authorized access but does not necessarily delete the game's authentication record; also complete the game-account deletion process above.

## What is not deleted

This process does not delete your Google or Facebook account, refund or cancel store purchases, remove provider-required security records, or erase local game records on another device. Clear app/browser data separately on every other device if desired. Provider backups and logs follow the provider's configured retention and applicable obligations.

## Browser companion

The current standalone Ember guest preview stores game data in browser storage and has no social authentication account to delete. Clear that site's browser storage to remove its guest progress. Do not confuse clearing browser data with deleting a future hosted authentication account.
