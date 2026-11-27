# Changelog — Hagidda Janaasada

All notable changes. Versions follow `pubspec.yaml` (app) and `assets/content/manifest.json` (content).

## [1.0.0+1] — unreleased (release candidate, NOT approved for publishing)

### Phase 6 — QA, optimization, release preparation (2026-11-27)
- **Fixed:** the amber review/status text failed WCAG contrast (4.17:1). It is now `#7F5810` (5.66:1).
- **Fixed:** tappable cards were not announced as one labelled button by screen readers (`AppCard` now merges semantics).
- **Fixed:** the language radio buttons had no screen-reader label (each row now merges into a single node).
- **Fixed:** reference chips were 40 px tall; they now meet the 48 px touch-target guideline.
- **Fixed:** the Privacy policy and About sheets could fill the whole screen and could not be closed by tapping outside; they are now capped at 85% height.
- **Added:** privacy policy inside the app (Settings → Information), in Somali, Arabic and English. Both stores require it.
- **Added:** launcher and store icons generated from the app logo (Android mipmaps, full iOS asset catalog, Play 512 px, App Store 1024 px without alpha).
- **Added:** Android release signing via `android/key.properties` (excluded from git), with a debug-key fallback that prints a warning.
- **Added:** iOS `ITSAppUsesNonExemptEncryption = false`, and `CFBundleName` set to `Hagidda`.
- **Removed:** the unused `cupertino_icons` dependency.
- **Build:** Kotlin incremental compilation disabled (the project is on D: and the pub cache on C:).
- **Tests:** accessibility guideline tests (tap targets, labels, contrast) in 3 languages; translation key parity; language persistence across restarts; release-config checks; integration test scaffold.
- **Docs:** final audit, QA, bug-fix, performance, security, privacy policy, Android and iOS guides, store listing, release checklist.

### Phase 5 — Offline-first architecture and content sync (2026-11-27)
- Versioned content packs on device, atomic activation, rollback, an HTTPS sync service with full verification, update controls in Settings, a publish tool, and a Supabase design (not deployed).

### Phase 4 — Illustrations (2026-11-26)
- 22 symbolic SVG diagrams with trilingual captions and a review status; a generator and an asset manifest.

### Phase 3 — Islamic content (2026-11-26)
- 36 steps and 8 duas in three languages, 97 checked references, school differences, a verification workflow and a validator.

### Phase 2 — Design system and screens (2026-11-26)
- Calm green/sand design system, reusable components, all screens, Somali-first localization, Arabic RTL.

### Phase 1 — Audit and architecture (2026-11-26)
- Requirements, screen flow, data model and roadmap.

## Content versions
- `2026.11.26-1`: first content pack. **0 items approved** (29 steps pending, 7 draft; 7 duas pending, 1 draft).
