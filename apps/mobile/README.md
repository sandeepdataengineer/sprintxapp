# SprintX mobile

![Seven screens rendered by the Flutter widget harness](../../docs/product/mobile-foundation.png)

This first Android and iOS Flutter build covers the visitor flow in [A1–A7](../../docs/product/SCREEN_INVENTORY.md). Tap the splash arrow, swipe horizontally or tap Next. Skip goes straight to welcome. Register and Sign In open the [account demo](lib/features/auth/).

## Try the account preview

![Sign-in, registration and four-digit recovery flow](../../docs/product/mobile-accounts.png)

Use fictitious data only. This build has no Firebase client, live email delivery, backend session or access to protected resources. Google and Facebook buttons explain their availability.

1. Select Sign In, then Fill demo credentials and Sign In. The fixture is `demo@example.com` with the initial test password `SprintX-demo`. Success opens the home feed. Remember me keeps only the email in this running instance.
2. Alternatively, select Register and complete the form. Use a unique test email and a password of at least eight characters. The form validates the profile fields locally and discards them. Sign in using the new email and password.
3. From Sign In, select Forgot Password? and enter the test email. Copy the displayed four-digit code. Resend changes it. Codes expire after five minutes. Set a different password and confirm it, then select Done on the confirmation sheet.
4. Sign in with the new password. Fill demo credentials still supplies the original sample values. Reload the browser or restart the app to reset all fixtures and return to the tour.

The preview keeps email addresses and keyed password comparison values in memory. The four-digit code is visible by design. Never use the fixture for production identity verification. Final provider policy, phone regions, required profile fields and consent requirements are pending.

## Explore the social preview

![Phase 3 screens](../../docs/product/mobile-social.png)

- **Home** shows trending articles. Filter by topic, pick a city and select Filters to limit the results to that city. Connections lists your sample network.
- **Explore** searches people, startups and articles. Open Bloom Robotics to see a startup profile, or James Ronald for the investor example. Follow and connection requests are local toggles.
- **Publish** creates a post in this session. Choose a cover or test photo (JPG or PNG up to 5 MB and 16 megapixels). The image stays in memory. A new post appears first in Home and under My articles.
- Open an article to read, like, comment, bookmark or copy its text. Swipe across the cover for related posts. Sharing only copies text to your clipboard.
- The bell opens a sample inbox. Accept Ashwin’s invitation, then return to Connections. Swipe a notification left to archive it. Use View archive to restore it.
- **Community** lets you try requesting or cancelling membership. **Profile** lists your articles, bookmarks and people to discover. Offer requests are a local demonstration and have no financial effect.

All accounts use the same sample identity and start with the same social data. Signing out clears posts, photos, comments, relationship changes and inbox actions. No social activity reaches another person or service. The two editorial images are generated artwork based on the design references.

## Run locally

Use Flutter 3.38.7 with Dart 3.10.7, the versions tested here. From the repository root, run the following commands with Flutter on PATH.

```sh
cd apps/mobile
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build bundle
```

For the existing cloud workspace, if Flutter is outside PATH, use the following first. The toolchain and cache live outside Git.

```sh
export HOME=/workspace/flutter-home
export PATH=/workspace/flutter/bin:$PATH
export PUB_CACHE=/workspace/pub-cache
```

For a device run, use `flutter doctor -v`, start an emulator or attach a device, then use `flutter devices` and `flutter run -d <device-id>` from this directory. Android requires the Android SDK, compatible JDK and accepted licenses. iOS requires macOS and Xcode. Confirm the development identifier `com.sprintxapp.sprintx` and signing settings before distribution.

## Verification and assets

Widget tests cover the five distinct illustrations, forward and reverse navigation, Skip, returning from welcome, demo registration, sign-in, password reset, accessible tap targets, reduced motion and double text scaling. Social tests cover feed filters, comments, bookmarks, photo validation, publishing, search, investor tabs, connection requests, inbox actions and session reset. The screenshots use the 430 × 932 design size. The asset bundle is a Flutter build check. Native packaging, system gestures, physical-device testing and signing need the corresponding platform tools.

The [theme](lib/app/theme.dart) and [router](lib/app/app.dart) are shared. The [onboarding feature](lib/features/onboarding/) owns the screens. The tour keeps only in-memory page position. No backend configuration or environment secrets are needed.

The SVGs in [assets/images](assets/images/) are local visual approximations of the supplied references. Replace them with reviewed vector exports when available. The native launcher icons use the teal mark without its small motto. Regenerate both platforms’ icons after changing the mark. The app uses locally packaged [Manrope](assets/fonts/Manrope-OFL.txt) and [Caveat](assets/fonts/Caveat-OFL.txt) fonts from Google Fonts under the SIL Open Font License.

## Try the mobile flow in a browser

The Flutter web target presents the same mobile flows at mobile width on a desktop and fills a phone viewport. It uses the same Dart entry point as the device builds. Roboto is bundled as a [local fallback](assets/fonts/Roboto_LICENSE.txt). This preview is separate from the planned Next.js user and admin apps.

From `apps/mobile` with the Flutter web SDK installed, run

```sh
flutter build web --no-web-resources-cdn --pwa-strategy=none
python3 -m http.server 3000 --directory build/web
```

Open port 3000 on the computer running the server. Rebuild after editing the Dart source or assets and refresh the browser.
