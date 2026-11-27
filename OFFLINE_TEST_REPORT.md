# Offline Test Report — Hagidda Janaasada

> Phase 5 · 2026-11-27 · `flutter analyze`: **no issues** · `flutter test`: **87 / 87 passed**

## 1. Automated tests

| File | Tests | What it covers |
|---|---|---|
| `test/content_sync_test.dart` | 27 | Offline startup, every sync success and failure path, recovery |
| `test/content_update_controller_test.dart` | 5 | Automatic and manual checks, 24 h limit, next-launch apply, clearing status |
| `test/widget_test.dart` | 32 | All screens, 3 languages × 4 screen sizes, Settings update section (3 languages) |
| `test/content_validation_test.dart` | 15 | Content integrity (Phase 3) |
| `test/illustration_test.dart` | 9 | Illustration assets (Phase 4) |

**How the network was simulated:**
- Sync tests use `package:http/testing.dart` `MockClient`, which acts as a fake server able to drop, slow down, corrupt or refuse responses.
- Downloaded packs go to a fresh temporary folder per test.
- No test touches the real network.
- The "approved" remote packs are **test-only fixtures** built in memory from the real content. They are never written to `assets/`.

## 2. Required scenarios

| Scenario | Result | Evidence |
|---|---|---|
| First launch without internet | ✅ Automated | `first launch without internet uses bundled content`. All widget tests also run with no network and bundled content. |
| Airplane mode / Wi-Fi and data disabled | ✅ Automated (simulated) | `no connection → offline`: a connection error is returned as `offline` and nothing changes. **⚠ Not run on a physical device** (no phone, emulator image or iOS device on this machine; correction 2026-11-27: an Android SDK does exist at `D:\android-toolchain\sdk`). |
| Slow internet connection | ✅ Automated (simulated) | `slow connection beyond timeout → offline, nothing changed` |
| Interruption during synchronization | ✅ Automated | `interruption during download keeps the previous working version`: the connection drops on the 3rd request, the previous pack stays active, and no staging folder is left |
| Backend unavailable | ✅ Automated | `backend unavailable (HTTP 503)` |
| Invalid or corrupted remote content | ✅ Automated | Checksum mismatch, invalid JSON, duplicate IDs (validator), unsupported schema, `min_app_version` too high, unpublished manifest, path traversal, non-https URL |
| Unapproved content | ✅ Automated | `unapproved religious content is never synchronized` |
| Missing remote illustrations | ✅ Automated | `missing remote illustration is rejected` |
| Successful content update | ✅ Automated | `successful update activates and survives restart`; `changed illustration is downloaded and used from disk` |
| Only necessary downloads | ✅ Automated | Unchanged illustrations: exactly 5 requests (manifest + 4 files). Same version: 1 request. Identical files are reused from the active pack. |
| Failed update and recovery | ✅ Automated | Damaged active pack → rollback to the previous one; damaged only pack → bundled; corrupt pointer → bundled; crash leftovers cleaned at startup |
| Application restart after synchronization | ✅ Automated | A fresh `ContentStore` and `ContentLoader` load the activated pack. Automatic updates apply on next launch. |
| All three languages offline | ✅ Automated | Widget tests: so/ar/en × 4 sizes, plus the Settings update section in all 3 languages |
| Male and female guidance offline | ✅ Automated | Gender view tests (Phase 3) and widget navigation tests |
| Keeps one previous version | ✅ Automated | `a later successful update keeps one previous version for rollback` |

## 3. Not executed (reported, not claimed)

| Test | Why not | How to run |
|---|---|---|
| Real airplane mode / Wi-Fi off on a phone | No phone, Android emulator image or iOS device on this computer (the Android SDK exists, but there is nothing to run on) | Install a debug build; toggle airplane mode; open every category; open Settings → Check now (with a configured URL) → expect the "No connection" message |
| Real slow network (2G / Edge) | Needs a device or emulator network shaping | Android emulator: Settings → Network → Edge; or Chrome DevTools throttling on the web build |
| End-to-end against a real backend | No backend deployed (needs approval) | After setup (`BACKEND_ARCHITECTURE.md` §4), build with `CONTENT_BASE_URL`; publish a test pack to a **staging** bucket |
| Atomic rename under power loss | Cannot simulate power loss in unit tests | Covered by design: rename-based swap plus hash re-verification at startup |
| iOS file-system behaviour | No macOS | Run the same test suite on macOS (`flutter test`); test on device |

## 4. Manual check performed
- The web reviewer build was rebuilt and opened at `http://localhost:8090`. Settings shows the new "Cusboonaysiinta nuxurka" section in the "not set up" state. (The web build has no on-device store, so online updates are always off there.)
