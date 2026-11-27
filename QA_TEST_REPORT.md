# QA Test Report — Phase 6

> **Superseded in part (2026-11-27):** the independent audit fixed further defects, raised the suite to **112 passing tests**, and removed the debug-signed AAB; the App Bundle now refuses to build without a release key. Current status: `FINAL_INDEPENDENT_AUDIT.md`, `RELEASE_BLOCKERS.md`, `PRODUCTION_READINESS_SCORECARD.md`.


> 2026-11-27 · Flutter 3.47.7 · Windows 11 · Android SDK 36 (`D:\android-toolchain\sdk`) · no phone, no emulator image, no macOS

## 1. Summary

| Suite | Result |
|---|---|
| `flutter analyze` | ✅ **No issues** |
| `flutter test` (unit + widget) | ✅ **101 passed, 0 failed, 0 skipped** |
| Integration test (`integration_test/app_flow_test.dart`) | ⛔ **Not run (unavailable)**: needs an Android device or emulator, and no emulator image is installed |
| Android release build | ✅ APK and AAB built (debug-signed, see `ANDROID_RELEASE_GUIDE.md`) |
| iOS build | ⛔ Not possible on Windows |
| Manual device testing | ⛔ Not possible (no device) |
| Manual browser testing (web reviewer build) | ✅ Performed in Phases 2–5 and Phase 6 (§4) |

## 2. Automated tests by area (101)

| File | Tests | Areas |
|---|---|---|
| `widget_test.dart` | 16 definitions → 31 cases | Language default and RTL; live switching; **no overflow** for 3 languages × 4 sizes (320×568 to 800×1280); large text (1.96×); gender sheet; categories without variants; step navigation and Finish; references and differences; duas RTL; illustrations in 3 languages; missing-asset fallback; Settings update section in 3 languages; release content gate |
| `content_validation_test.dart` | 15 | Pack parses; 0 validator errors; only expected warnings; nothing verified or approved by AI; 3 languages complete; hadith URLs and grades; weak narrations not sole proof; Qur'an byte-for-byte; male/female views; store build hides unapproved; rejected hidden |
| `illustration_test.dart` | 9 | Asset paths and pubspec registration; no duplicates; illustration ↔ step matching; captions and alt text in 3 languages; offline-safe SVGs; none approved; store gate; manifests agree |
| `content_sync_test.dart` | 27 | Offline first launch; not configured; non-https; success and restart; minimal downloads; changed illustration; up to date; checksum; bad JSON; unapproved; unpublished; duplicate IDs; schema and app version; missing illustration; path traversal; HTTP 503; offline; slow (timeout); interruption keeps previous; rollback chain; damaged pack; corrupt pointer; staging clean-up; unsafe versions; version compare |
| `content_update_controller_test.dart` | 5 | Not configured; disabled / 24 h limit; manual apply; automatic applies next launch; clear status |
| `quality_test.dart` | 10 definitions → 14 cases | ARB key parity (so/ar/en); no empty messages; Arabic script; **language persists after restart**; privacy policy reachable (3 languages); version constant = pubspec; no debug banner or hard-coded URL; no secrets; **accessibility guidelines** (Android/iOS tap target, labelled tap targets, WCAG text contrast) on Home, Duas, Settings in 3 languages, plus the gender sheet, overview and step viewer including the reference chips |

## 3. Requested functional areas

| Area | Automated | Notes |
|---|---|---|
| Splash | ✅ (integration test written, not run) | Visual check in the browser in Phase 2 |
| Home | ✅ | Categories, counts, review banner |
| Male/female selection | ✅ | Shown only where the content differs |
| Washing, shrouding, prayer, burial | ✅ | Gender-specific steps verified |
| Supplications | ✅ | Arabic RTL, meaning, sources |
| Step-by-step navigation, back actions | ✅ | Next, Previous, Finish, back to the overview |
| References | ✅ | Graded labels, references screen |
| Illustrations | ✅ | Captions, tag, fallback |
| Settings and language selection | ✅ | Live switch, persistence |
| Offline mode | ✅ | Bundled first launch; all widget tests run with no network |
| Content synchronization | ✅ | 32 sync and controller tests with a mock server |
| Accessibility | ✅ | Guideline tests. Real TalkBack/VoiceOver not tested |

## 4. Manual testing performed (web reviewer build, browser pane, mobile viewport 375×812)
- **Phases 2–5:** splash, home, gender sheet, overview, step viewer (Arabic text block, differences panel, graded references), references screen, duas, settings, Arabic RTL, dark mode, English.
- **Phase 6:** Settings → Privacy policy sheet; the review banner with the darker amber; the Settings updates section. See §6.

## 5. Not executed (reported, not claimed)

| Test | Reason |
|---|---|
| Integration test on a device | No emulator image or phone |
| Real airplane mode, slow or unstable network on a phone | No device. Simulated in `content_sync_test.dart` |
| Small and large Android devices, iPhone sizes (real hardware) | No device. Widget tests cover 320–800 px widths |
| Arabic font rendering and diacritics on real Android and iOS | No device. No Arabic font is bundled yet (system fonts) |
| TalkBack / VoiceOver | No device |
| iOS build and tests | No macOS |
| End-to-end sync against a real host | No host deployed (needs approval) |

## 6. Phase 6 manual check results (web reviewer build, http://localhost:8090, 375×812)

| Check | Result |
|---|---|
| Splash → Home | ✅ Logo, name and tagline; Home with the review banner |
| Settings: content updates section | ✅ "Nooca nuxurka 2026.11.26-1 · ku jira app-ka", "Weli ma jirto", "not set up" message |
| Settings → Privacy policy | ✅ Opens with the full Somali text |
| Closing the privacy sheet by tapping outside | ❌ → **fixed** (bug #13): the sheet filled the screen. Confirmed by an automated test, fixed, test passes |
| Footer | ✅ Shows only the app version; the content version moved into the updates section |
| Escape key closes the sheet (web only) | ⚠️ No. Not applicable on phones, where swipe down, tap outside and the back gesture work |
| Browser preview responsiveness | ⚠️ The preview pane occasionally applied a tap one action late (pane throttling). The same flows pass in the automated tests |
