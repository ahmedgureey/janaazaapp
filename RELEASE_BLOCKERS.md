# Release Blockers & Issue Register — Hagidda Janaasada

> Independent audit, 2026-11-27. **P0** = critical release blocker · **P1** = high · **P2** = medium · **P3** = minor.
> Status: ✅ fixed in this audit (with a test) · ❌ open · 📝 documented / accepted.

## P0 — Critical release blockers (all open → NO GO)

| ID | Issue | Evidence | Owner |
|---|---|---|---|
| P0-1 | **No religious content is scholar-approved.** 0/36 steps, 0/8 duas, 0/22 illustrations. A store build shows no guidance at all | Counted from `assets/content/*.json` and `illustrations.json`; test *store builds show nothing until scholars approve* | Scholars |
| P0-2 | **8 draft items** have unresolved sources: missing proof for covering the awrah; takbir 2/3 placement; weak hadith for the 5-piece female shroud; athar-only child dua; 2 omitted Arabic originals | `CONTENT_VERIFICATION_REPORT.md` §2 | Scholars |
| P0-3 | **Placeholder app ID** `com.example.hagahajanazada` (Android and iOS). Google Play rejects it, and it cannot be changed after the first upload | `build.gradle.kts`, `project.pbxproj` | Owner decision |
| P0-4 | **No release signing key.** Only debug-signed artifacts exist. The App Bundle build now refuses to run without `key.properties` (fixed safeguard) | `apksigner`: "CN=Android Debug"; Gradle guard | Owner |
| P0-5 | **No on-device testing and no iOS build.** No phone, emulator image or Mac is available | `flutter doctor -v`, `flutter devices` | Owner / tester |

## P1 — High

| ID | Issue | Status |
|---|---|---|
| P1-1 | An older downloaded pack overrode newer bundled content after an app update (corrections would never reach updated users) | ✅ Fixed (`ContentLoader`), with a test |
| P1-2 | Release App Bundle could be built and uploaded with the debug key | ✅ Fixed (Gradle refuses `bundleRelease` without `key.properties`) |
| P1-3 | The approval gate in update packs is self-declared, because the manifest is unsigned. Anyone able to write to the host could push "approved" content | ❌ Open. **Must be fixed before configuring `CONTENT_BASE_URL`** (Ed25519 manifest signature). Not a risk today: no URL is compiled in |
| P1-4 | Somali UI and content wording not reviewed by a native-speaking scholar | ❌ Open |
| P1-5 | No Arabic font bundled; tashkeel rendering not checked on real devices | ❌ Open (needs approval to add a font file) |
| P1-6 | Privacy policy URL, support email and developer contact not yet provided | ❌ Open (owner) |
| P1-7 | Undocumented *review* APKs (showing unapproved content) sat next to the store APK | 📝 Documented in `ANDROID_RELEASE_GUIDE.md` §6; review builds must never be distributed publicly |

## P2 — Medium

| ID | Issue | Status |
|---|---|---|
| P2-1 | A malformed manifest (huge numbers, long suffix, bad `min_app_version`) threw an exception instead of `rejected`, causing an unhandled async error at every launch | ✅ Fixed, with tests |
| P2-2 | A stale "pending" flag (after rollback) blocked updates; "Check now" did not apply an already-downloaded pack | ✅ Fixed, with tests |
| P2-3 | A corrupted stored preference (gender, theme) crashed the app before `runApp` | ✅ Fixed, with a test |
| P2-4 | Downloaded illustrations were not re-verified at startup | ✅ Fixed (hash check in `readPack`), with a test |
| P2-5 | Downloads were buffered fully in memory before the size check (risk of running out of memory) | ✅ Fixed (streamed with a byte limit), with a test |
| P2-6 | A failure deleting an old pack (file lock) was reported as a rejected update | ✅ Fixed (best-effort housekeeping) |
| P2-7 | The validator did not check illustrations (unknown steps, early approval, captions) | ✅ Fixed, with a test |
| P2-8 | Disclaimer ("consult a scholar or imam") is only in Settings → About, so first-time users may never see it | ❌ Open. A design decision: suggest one line on Home |
| P2-9 | Backend design: the "approval required" DB constraint does not stop a publisher filling `approved_by` | 📝 Documented. Fix before deploying a backend |
| P2-10 | iPad support enabled (`TARGETED_DEVICE_FAMILY 1,2`), so iPad screenshots would be required; no `PrivacyInfo.xcprivacy` verified | ❌ Open (Mac needed) |

## P3 — Minor

| ID | Issue | Status |
|---|---|---|
| P3-1 | Home showed the *male* step count before the man/woman choice (washing: 6 vs 7 for women) | ✅ Fixed, with a test |
| P3-2 | Splash held 0.5 s after its animation (urgent users) | ✅ Reduced to 0.15 s (total about 1.05 s) |
| P3-3 | Text-size slider unnamed for screen readers; decorative "A"s were read aloud | ✅ Fixed |
| P3-4 | `url_path` accepted odd characters; asset paths differing only by case | ✅ Fixed, with tests |
| P3-5 | Dead compatibility getters; `intl: any` unpinned; iOS `CFBundleLocalizations` missing; integration test not isolated from leftover packs | ✅ Fixed |
| P3-6 | "Continue where you left off" (FR-12) never implemented | ❌ Open (feature; not added, per the "no new features" rule) |
| P3-7 | `Dua.gender` parsed but not used for filtering (all duas are currently "both") | ❌ Open (latent) |
| P3-8 | Text scaling multiplies a linear factor (Android 14 non-linear scaling flattened) | ❌ Open |
| P3-9 | `INTERNET` permission declared even though updates are off | 📝 Accepted: it is a normal permission with no user prompt, and keeps the update path ready |
| P3-10 | Universal APK is 52.5 MB (3 ABIs) | 📝 Accepted: Play delivers per-device splits from the AAB (about 17–21 MB) |
| P3-11 | Illustrations keep a light background in dark mode | 📝 Accepted (design) |
| P3-12 | Escape key does not close bottom sheets on the web preview | 📝 Web only; not applicable to phones |
