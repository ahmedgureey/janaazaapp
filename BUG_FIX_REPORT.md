# Bug Fix Report — Phase 6

> 2026-11-27. Each bug was found by an automated test, by reading the code, or by running a build. Each fix was verified by re-running the relevant test or build.

| # | Severity | Bug | How found | Fix | Verified by |
|---|---|---|---|---|---|
| 1 | High (accessibility) | Amber status / review-banner text had a contrast ratio of **4.17:1**, below WCAG AA (4.5:1), in all 3 languages | `textContrastGuideline` test | `AppColors.warning` `#9A6B12` → `#7F5810` (**5.66:1**), same hue | `quality_test.dart` accessibility tests pass |
| 2 | High (accessibility) | The language radio buttons in Settings were **unlabelled tappable nodes**, so a screen reader announced three nameless radios | `labeledTapTargetGuideline` test | Each row is wrapped in `MergeSemantics`, so it is announced as "English, radio button, selected" | Same test passes |
| 3 | Medium (accessibility) | Tappable cards (category tiles, gender options) exposed the tap target separately from their text | Code review prompted by #2 | `AppCard` wraps tappable cards in `MergeSemantics` with `button: true` | Accessibility tests |
| 4 | Medium (accessibility) | Reference chips were **40 px** tall, below the 48 px guideline | Code review; the test didn't reach them because they were below the visible area | Minimum height raised to `AppSizes.minTouchTarget` (48); the test now scrolls to the chips | `androidTapTargetGuideline` / `iOSTapTargetGuideline` pass |
| 5 | High (store compliance) | **No privacy policy inside the app.** Both stores require it to be reachable in the app | Store-requirement research | Settings → Information → Privacy policy (offline, so/ar/en) | Widget test |
| 6 | High (release) | Release builds were **signed with the debug key**, with no release-signing path | Gradle audit | `key.properties`-based signing config with a warning fallback; keys excluded in `.gitignore` | Build log shows the warning when no key is present |
| 7 | High (build) | `flutter build apk` failed: **"Unable to establish loopback connection"** (Java Unix-domain socket creation fails in this Windows environment) | Running the build | Workaround: run the build with `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=D:\jtmp`. Environment-specific; documented in `ANDROID_RELEASE_GUIDE.md` and not committed into the project | Gradle runs past the error |
| 8 | High (build) | Kotlin compile failed: **"Could not close incremental caches"** (project on D:, pub cache on C:) | Running the build | `kotlin.incremental=false` in `android/gradle.properties` | Next build |
| 9 | Medium | Default Flutter launcher icons, unsuitable for the store | Asset audit | Icons generated from `AppLogoPainter`: Android mipmaps, iOS asset catalog (RGB, no alpha), store icons | Files inspected visually; iOS PNG header shows colour type 2 (RGB) |
| 10 | Low | Unused dependency `cupertino_icons` | Dependency audit | Removed | `flutter analyze` and tests |
| 11 | Low | iOS `CFBundleName` was lowercase `hagahajanazada` | Config audit | Set to `Hagidda` | — |
| 13 | Medium (usability) | The Privacy policy and About sheets grew to **full screen** with long text (Somali, English), leaving **no dimmed area to tap** to close them; only the small drag handle worked | Manual browser check, then confirmed by a new automated test (tap outside → sheet must close: failed for so/en, passed for ar) | Sheets capped at 85% of screen height | `quality_test.dart` privacy tests pass in all 3 languages |
| 12 | Info | Phase 2 and 5 documents said "no Android SDK on this machine". That was **wrong**: the SDK is at `D:\android-toolchain\sdk` and was missed because only the default locations were checked | `flutter doctor -v` | Corrected in `OFFLINE_TEST_REPORT.md` notes and in this report | — |

Bugs found and fixed in earlier phases are listed in `CHANGELOG.md`, for example the full-screen bottom bar (Phase 2), the web compile error for local SVG files (Phase 5) and the Windows path regex (Phase 5).
