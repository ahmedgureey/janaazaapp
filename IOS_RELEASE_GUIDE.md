# iOS Release Guide — Hagidda Janaasada

> **Status: iOS has NOT been built.** This computer runs Windows and has no Xcode, so no iOS build, signing or simulator test was possible. Everything below must be done on a Mac.
> Requirements were checked against Apple's official documentation on 2026-11-27.

## 1. Current configuration (verified in the repository)

| Item | Value | Action |
|---|---|---|
| Bundle identifier | `com.hage.janaazo`, team `P3PV2M2F6C`, automatic signing | ✅ Set 2026-12-03. Export with `flutter build ipa --release --export-options-plist=ios/ExportOptions.plist` (Xcode must be signed in to the Apple account) |
| Display name | `Hagidda Janaasada` (`CFBundleDisplayName`) | ✅ |
| Bundle name | `Hagidda` (`CFBundleName`, ≤ 15 characters) | ✅ |
| Version / build | From `pubspec.yaml`: `1.0.0+1` | ✅ Increase the `+N` build number for every upload |
| Deployment target | iOS 15.0 | ✅ Meets the iOS 13 minimum now and the iOS 15 minimum announced for April 2027 |
| App icons | All sizes generated from the app logo: full-bleed, RGB, no alpha (`tool/icons/generate_icons_test.dart`) | ✅ |
| Launch screen | `LaunchScreen.storyboard`, background `#FAF8F4` | ✅ |
| Permissions (`NS…UsageDescription`) | None. The app uses no camera, location, photos, contacts or tracking | ✅ |
| Export compliance | `ITSAppUsesNonExemptEncryption = false` added (HTTPS only) | ⚠️ See §4 |
| Orientation | Portrait plus landscape (Flutter default) | Optional: restrict to portrait |

## 2. Toolchain requirements
- **Now:** uploads must be built with **Xcode 26+ and the iOS 26 SDK** (since 2026-04-28).
- **From April 2027:** the iOS 27 SDK and a minimum deployment target of iOS 15. The current iOS 15.0 target already complies.
- **On the Mac:** install Flutter 3.47.x (the same as this project) and CocoaPods or Swift Package Manager (Flutter's default).

## 3. Build steps (on macOS)
```bash
flutter pub get
flutter test                       # must pass (currently 112 tests)
open ios/Runner.xcworkspace        # set Team, final bundle ID, Signing → Automatic
flutter build ipa --release        # (add --dart-define=CONTENT_BASE_URL=... if updates are approved)
```

Then upload `build/ios/ipa/*.ipa` with Xcode Organizer or Transporter, and distribute it to **TestFlight** first.

## 4. Privacy and compliance
- **Privacy manifest (`PrivacyInfo.xcprivacy`):** Apple requires reasons for "required-reason APIs".
  - The Flutter engine, `path_provider` and `shared_preferences` are on Apple's commonly-used-SDK list and ship their own manifests in current versions. *Verify this in the Xcode privacy report: Product → Archive → Generate Privacy Report.*
  - The app's own Dart code calls no required-reason APIs directly.
  - If the report shows gaps, add a `PrivacyInfo.xcprivacy` to Runner with `NSPrivacyTracking = false`, no collected data types, and reasons `CA92.1` (UserDefaults) and `C617.1` (file timestamps).
- **App Privacy label:** "Data Not Collected" (see `STORE_LISTING.md` §6).
- **Privacy policy:** a URL is required in App Store Connect, and the policy is reachable inside the app (Settings → Privacy policy).
- **Export compliance:** the app only makes standard HTTPS requests. Flutter's `HttpClient` uses the engine's bundled TLS rather than `URLSession`, so confirm with Apple's export-compliance questionnaire that standard HTTPS remains exempt before relying on the `false` setting.
- **Age rating:** complete the updated questionnaire (expected 4+).
- **Guideline 1.1.5:** "inaccurate or misleading quotations of religious texts" is prohibited, which is another reason **scholar approval is mandatory before submission**.

## 5. Screenshots
- **Required:** iPhone (Dynamic Island) 1320×2868 or 1179×2556, plus iPad 13" (2064×2752) if iPad stays enabled.
- **To avoid needing iPad screenshots:** set `TARGETED_DEVICE_FAMILY = 1` (iPhone only).

## 6. Not done here (needs a Mac and an Apple Developer account)
- Signing certificates and provisioning profiles.
- `flutter build ipa`, archive and upload.
- Simulator or device testing, including VoiceOver in Arabic (RTL).
- The Xcode privacy report.
