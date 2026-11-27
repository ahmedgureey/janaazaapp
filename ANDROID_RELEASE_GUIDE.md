# Android Release Guide — Hagidda Janaasada

> Phase 6 · 2026-11-27. Requirements were checked against Google's official documentation on 2026-11-27.

## 1. Configuration (verified in the built APK with `aapt2 dump badging`)

| Item | Value | Status |
|---|---|---|
| Application ID | `com.example.hagahajanazada` | ❌ **Blocker.** Google Play does not accept `com.example`. Change `namespace` and `applicationId` in `android/app/build.gradle.kts` (and move `MainActivity.kt` to the matching package) |
| App label | `Hagidda Janaasada` | ✅ |
| Version | versionName `1.0.0`, versionCode `1` (from `pubspec.yaml` `1.0.0+1`) | ✅ Increase `+N` for every upload |
| SDK levels | compileSdk 36, **targetSdk 36**, minSdk 24 | ✅ Google Play requires target API 36 for new apps and updates (since 2026-08-31) |
| Native code | arm64-v8a, armeabi-v7a, x86_64 | ✅ |
| 16 KB page size | `zipalign -c -P 16` → **Verification successful** | ✅ (enforced for updates from 2027-02-01) |
| Permissions | `INTERNET` (optional content updates) + AndroidX internal `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | ✅ Minimal |
| Icons | Generated `mipmap-*/ic_launcher.png` from the app logo | ✅ (adaptive icon optional) |
| Splash | `launch_background` uses `@color/launch_background` (light `#FAF8F4`, dark `#0F1513`) | ✅ |

## 2. Release signing (keys are NOT in the repository)

`android/app/build.gradle.kts` reads `android/key.properties`. **No keystore was created**, because that requires the owner's approval and safekeeping.

1. Create an upload keystore (keep it and its passwords safe, with a backup):
   ```powershell
   keytool -genkey -v -keystore D:\keys\hagidda-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties`. It is already git-ignored:
   ```properties
   storePassword=<password>
   keyPassword=<password>
   keyAlias=upload
   storeFile=D:/keys/hagidda-upload.jks
   ```
3. Google Play enrols new apps in **Play App Signing** automatically; your key is the *upload* key.

Without `key.properties`, release builds are signed with the **debug key**. The current artifacts are debug-signed (verified below) and **must not be uploaded**.

## 3. Build commands
```powershell
flutter test
```
```powershell
flutter build apk --release
```
```powershell
flutter build appbundle --release
```
Add `--dart-define=CONTENT_BASE_URL=https://…` only after a content host has been approved.

### Environment notes for this PC (not project settings)
- **Java socket error.** "Unable to establish loopback connection" (Unix-domain socket `Invalid argument`) happens in this Windows environment. Run the build with a short socket folder:
  ```powershell
  $env:JAVA_TOOL_OPTIONS='-Djdk.net.unixdomain.tmpdir=D:\jtmp'; flutter build apk --release
  ```
- **Kotlin incremental caches.** "Could not close incremental caches" happens because the project is on D: and the pub cache is on C:. Fixed for everyone by `kotlin.incremental=false` in `android/gradle.properties`.

## 4. Play Console steps (owner)
1. Developer account. **New personal accounts** need a **closed test with at least 12 testers opted in for 14 consecutive days** before production access.
2. Create the app with the final package name, then upload the **AAB**.
3. Store listing (`STORE_LISTING.md`), privacy policy URL, **Data safety** ("no data collected"; confirm the hosting logs first), **content rating** (IARC questionnaire), target audience, ads declaration ("no ads").
4. Internal test → closed test (12 testers × 14 days) → production. **Only after scholar approval and owner approval.**

## 5. Artifacts built on 2026-11-27 (actual)

| Artifact | Path | Size | SHA-256 (prefix) | Signed with |
|---|---|---|---|---|
| Release APK (universal, 3 ABIs) | `build\app\outputs\flutter-apk\app-release.apk` | 55,028,174 bytes (52.5 MB) | `d238d636f230a488…` | **Android Debug** certificate (verified with `apksigner`) |
| Release App Bundle | `build\app\outputs\bundle\release\app-release.aab` | 53,650,921 bytes (51.2 MB) | `58cb0fbc964560e0…` | Debug key (no `key.properties`) |

- **Build times:** final rebuild 84 s (APK) and 34 s (AAB); the first cold build took 197 s.
- **Store build content:** these artifacts were built **without** `SHOW_DRAFT_CONTENT`, so they show **no religious content** ("Content under review") until items are approved. This is intended.
- **Size:** the universal APK contains three architectures. Google Play delivers per-device splits from the AAB; for a smaller test APK, use `flutter build apk --split-per-abi`. Each `libapp.so` is about 6.5–7.1 MB.
- **Not done:** installing and running on a device. No phone is connected and no emulator image is installed.
