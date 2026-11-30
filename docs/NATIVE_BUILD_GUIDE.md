# Publishing checklist

## Identifiers and versions

Display name: **Lumen Tiles · 2048** (store availability/trademark clearance remains owner verification).
Android application/namespace: `com.vaibhavsonkusare.puzzle_2048`.
iOS bundle: `com.vaibhavsonkusare.puzzle2048` (iOS identifiers omit underscores).
Version `1.0.0+1`. Reserve identifiers in both stores; uniqueness is not guaranteed until reservation. Increment build number for each upload.

## Build and signing

```sh
cd flutter
flutter build apk --debug
flutter build appbundle --release   # unsigned without key.properties
flutter build ios --simulator --debug --no-codesign  # macOS only
```

Unsigned AABs are compilation artifacts, not store-uploadable packages. No release build silently uses a debug key.

For signed Android builds create ignored `android/key.properties`:

```
storeFile=upload.jks
storePassword=YOUR_SECRET
keyAlias=YOUR_ALIAS
keyPassword=YOUR_SECRET
```

Put the keystore at `android/app/upload.jks` locally. Back it up securely. CI uses `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` GitHub Secrets and a `release` environment. Add owner protection to that environment. Tagged `v*` workflows build signed candidates and a draft GitHub release, never publish to stores. iOS distribution additionally needs an Apple team, signing certificate, provisioning profile and archive/export validation on macOS.

## Before release

1. Create Google Play and Apple Developer accounts, reserve the app and product IDs, configure ₹99 suggested price and sandbox testers.
2. Finish cryptographic/store-backed entitlement verification and transaction/revocation acceptance. See MONETIZATION.md.
3. Replace all sample AdMob app and unit IDs, configure UMP messages and test devices. Add required iOS SKAdNetwork entries from the current Google setup guide; decide ATT/tracking behavior from the actual SDK configuration.
4. Supply developer support email, legal/business identity and hosted public privacy/terms URLs. The in-app legal text is explicitly a preview draft until these are provided.
5. Review privacy/data safety drafts against the exact SDK versions, markets and audience. Confirm age rating questionnaire (no violence/chat/user-generated content; ads and purchases present). Do not declare child-directed status without configuring the corresponding ad restrictions.
6. Capture real Android and iPhone/iPad screenshots at current store-required sizes. `docs/store/*preview.png` are widget-rendered design previews, not device acceptance screenshots.
7. Run airplane mode, save/restore, all modes, accessibility/text scaling, tablet/rotation, interruption and 60 FPS profiling on low-end Android and iOS devices. Validate native icon/splash on Android 12+ and iOS.
8. Run CI, inspect artifacts, install the debug APK, then signed release testing tracks/TestFlight after owner approval. Complete store listing, licences, export compliance and review notes.
9. Obtain final owner approval before production submission.

## Downloading builds

Repository → Actions → Mobile quality and builds → successful run → Artifacts → android-debug-apk. Signed candidates use the separate workflow. Artifacts require GitHub sign-in and have retention limits. Inspect run status; workflow creation is not proof of a successful build.

## Store materials

Original app icon and 1024×500 feature graphic are in `docs/store/`. `STORE_LISTING.md`, `DATA_SAFETY.md`, `PRIVACY_POLICY.md` and `TERMS.md` are release drafts. The app uses system typography; preview typography is host-rendered. Third-party package licences are available through Settings → About → Licences.
