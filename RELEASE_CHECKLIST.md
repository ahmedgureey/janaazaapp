# Release Checklist — Hagidda Janaasada 1.0.0

> ✅ done · ❌ open (blocker) · ⚠️ open (required, not a code issue) · ➖ not applicable
> **Current status: NOT READY FOR RELEASE**, because items marked ❌ remain open.

## A. Religious content (blocks release)
- ❌ **Every essential step and dua approved by a named scholar**: currently **0 of 44** (29 steps + 7 duas pending; 7 steps + 1 dua draft).
- ❌ The 8 draft items resolved (missing sources, weak narrations, unverified Arabic wording).
- ❌ Somali translation reviewed by a native speaker with religious knowledge.
- ❌ Illustrations approved, each after its step (`VISUAL_REVIEW_CHECKLIST.md`).
- ✅ The validator enforces scholar approval; the publish tool refuses unapproved content; store builds hide unapproved content.

## B. Identity and configuration
- ❌ **Final application / bundle ID** chosen (currently `com.example.hagahajanazada`, which Google Play rejects).
- ✅ App name "Hagidda Janaasada" on Android and iOS.
- ✅ Version 1.0.0+1 (`pubspec.yaml`), checked against `AppConstants` by a test.
- ✅ Launcher and store icons generated from the logo.
- ✅ Native splash background colour (Android light/dark, iOS).
- ✅ Target SDK 36 / min SDK 24 (meets Google Play's API-36 requirement).
- ✅ iOS deployment target 15.0.
- ⚠️ Arabic font bundled (Amiri / Noto Naskh) and diacritics proof-read on real devices.

## C. Android
- ✅ Release signing reads `android/key.properties`; keys are git-ignored.
- ❌ Upload keystore created by the owner and stored safely (with a backup).
- ✅/❌ Release APK and AAB built locally (see `ANDROID_RELEASE_GUIDE.md` §5). Currently **debug-signed**, so not uploadable.
- ⚠️ Play Console: the new personal-account rule requires a closed test with **12 testers for 14 days** before production.
- ⚠️ Data safety form ("no data collected"), content rating (IARC), privacy policy URL, store listing and screenshots.
- ⚠️ Verify 16 KB page-size alignment before 2027-02-01 (Flutter 3.47 / NDK r28 are expected to comply; check in Play Console's App Bundle Explorer).

## D. iOS
- ❌ Built on macOS with Xcode 26+ (not possible on this Windows PC).
- ⚠️ Apple Developer account, signing, TestFlight.
- ⚠️ Xcode privacy report checked (`PrivacyInfo.xcprivacy`); export-compliance answer confirmed.
- ⚠️ Screenshots (iPhone, plus iPad if supported); age rating questionnaire.

## E. Quality
- ✅ `flutter analyze`: no issues.
- ✅ `flutter test`: all automated tests pass (see `QA_TEST_REPORT.md`).
- ✅ Accessibility guidelines (tap targets, labels, contrast) in 3 languages.
- ❌ On-device manual test pass: Android low-end and high-end, iPhone; airplane mode; TalkBack/VoiceOver in Arabic.
- ⚠️ Integration test run on a device (`integration_test/`): scaffold exists, needs a device.

## F. Privacy and legal
- ✅ No accounts, ads, analytics or tracking. The privacy policy matches the code and is shown in the app.
- ⚠️ Privacy policy hosted at a public URL; developer contact and support email filled in.
- ⚠️ If online updates are enabled: choose a host, check its log retention, and update the privacy policy.

## G. Owner approval
- ❌ **Explicit final approval from the owner before any publishing.** Nothing has been published.
