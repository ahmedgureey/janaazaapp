# Changelog — Hagidda Janaasada

All notable changes. Versions follow `pubspec.yaml` (app) and `assets/content/manifest.json` (content).

## [1.0.0+1] — unreleased (release candidate, NOT approved for publishing)

### Owner-requested clean-up (2026-11-27)
- **References** show only the book and hadith/verse number (e.g. "Saxiix al-Bukhaari 1253"), as plain text; tapping opens nothing. The References screen on Home lists the same.
- **Removed from the UI:** the review banner, the "Sugaya hubin" status tags, the "Sawir lama ansixin" image tag, the "updates not set up" message, the Privacy policy entry in Settings, and the "Ducooyinka la xiriira" links. Content statuses are unchanged (0 approved); store builds still show only approved content.
- **Duas:** when a dua's existing note is about men and women (the funeral-prayer dua: masculine "lahu" / feminine "lahaa"), it opens in a collapsible "Ragga iyo dumarka: farqiga" panel. No Arabic text was added or changed.
- Note: the store listing still needs a privacy-policy URL (Google Play requirement); PRIVACY_POLICY.md is kept for that.
- **Tests:** 137 passing.

### Accessibility (2026-11-27)
- **Large text (up to 200%):** step buttons stack full-width instead of being cut; screen titles are never truncated; the theme choice becomes a radio list.
- **Contrast:** control borders (outlined buttons, radios, segments) now meet 3:1 (light 3.67:1, dark 3.91:1); the selected theme option is bold, not shown by colour alone.
- **Reduced motion:** splash, page transitions, step changes and the progress bar respect the system "remove animations" setting.
- **Screen readers:** headings marked; Arabic text tagged as Arabic for TalkBack/VoiceOver; the step progress is announced on change.
- **Tests:** 140 passing (18 new accessibility tests). TalkBack/VoiceOver on real devices not yet tested. ACCESSIBILITY_REPORT.md.

### Navigation and user-journey optimization (2026-11-27)
- **Next stage:** the last step of a stage links straight to the first step of the next stage (Back: that stage's list → Home).
- **Finish** on the last step returns to Home instead of the step list just read.
- **Related duas:** steps and stage lists link to the dua narrated in the same hadith (derived from existing references; no data change), opening the single authoritative dua card.
- **References** moved from Settings to Home (one entry point).
- **System Back** on the Duas or Settings tab returns to the Guide tab instead of closing the app.
- Finish button shows the full word on narrow phones (icon removed).
- **Tests:** 122 passing (10 new navigation tests).

### Somali language refinement (2026-11-27)
- **UI text:** clearer Somali labels (Hagaha, Ducooyinka, Dejinta, Kafanidda meydka, Aasidda meydka, Kii hore, Midabka shaashadda, Taleefanka); shorter, plainer sync, privacy, disclaimer and review-banner messages; fixed a doubled word ("ah ah") in the privacy policy.
- **Content (Somali fields only):** grammar, spelling (`ka dib`, `dembi`) and terminology fixes in 15 steps and 3 dua translations; Arabic, English, references and statuses unchanged. Content version `2026.11.27-1`.
- **Docs:** SOMALI_LANGUAGE_REPORT.md (glossary, before/after, items for scholar review).

### UI/UX redesign (2026-11-27)
- Timeline-style Home, grouped step lists, flatter reference rows, accent-bar notes; no change to colors, data or logic.

### Independent final audit (2026-11-27)
- **Fixed:** newer bundled content (after an app update) now replaces older downloaded packs (P1).
- **Fixed:** Gradle refuses to build a release App Bundle without a release key (P1).
- **Fixed:** malformed update manifests are rejected instead of throwing; downloads are streamed with a size limit; a stale pending-update flag can no longer block updates; "Check now" applies an already-downloaded pack; downloaded illustrations are re-verified at startup; old-pack clean-up is best-effort (P2).
- **Fixed:** corrupted stored preferences can no longer crash startup (P2).
- **Fixed:** the validator now checks illustrations (unknown steps, early approval, captions) (P2).
- **Fixed:** Home no longer shows a gender-specific step count before the man/woman choice; splash hold cut from 0.5 s to 0.15 s; text-size slider labelled for screen readers; stricter `url_path` and case-insensitive duplicate-asset checks; dead getters removed; `intl` pinned; iOS `CFBundleLocalizations`; integration test isolated (P3).
- **Docs:** corrected false or outdated claims (reference counts, sources split, git status, risk table, test counts); reconciled the Phase 1 documents; added FINAL_INDEPENDENT_AUDIT, PRODUCTION_READINESS_SCORECARD, RELEASE_BLOCKERS, POST_LAUNCH_MAINTENANCE.
- **Tests:** 112 passing (11 new regression tests).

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
- 36 steps and 8 duas in three languages, 97 distinct references (91 checked online; the 6 Dorar references were seen only as search extracts), school differences, a verification workflow and a validator.

### Phase 2 — Design system and screens (2026-11-26)
- Calm green/sand design system, reusable components, all screens, Somali-first localization, Arabic RTL.

### Phase 1 — Audit and architecture (2026-11-26)
- Requirements, screen flow, data model and roadmap.

## Content versions
- `2026.11.27-1`: Somali wording only (15 steps, 3 duas). Statuses unchanged: **0 items approved**.
- `2026.11.26-1`: first content pack. **0 items approved** (29 steps pending, 7 draft; 7 duas pending, 1 draft).
