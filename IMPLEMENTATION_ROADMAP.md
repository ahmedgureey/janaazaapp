# Hagidda Janaasada — Implementation Roadmap

> Created in Phase 1, updated through Phase 6 (2026-11-27). Overall release status: **NOT READY FOR RELEASE** (see "Status of all phases").
> Each phase ends with a review checkpoint; no phase starts without owner approval.

---

## Phase 1 — Audit & architecture ✅
- Audited the project: it is an unmodified Flutter counter template; no content, assets, l10n or screens.
- Produced `REQUIREMENTS.md`, `SCREEN_FLOW.md`, `DATA_MODEL.md`, `IMPLEMENTATION_ROADMAP.md`.
- No source code, configuration or packages changed.

**Exit:** owner answers the decisions in §7 below.

---

## Phase 2 — Foundation & UI design system ✅ (completed 2026-11-26, awaiting approval)
Goal: a running, localized, RTL-capable app with the new visual identity.

**Done**
- [x] Dependencies added (minimal): `flutter_localizations` (SDK), `intl`, `shared_preferences`. **No state-management package** — plain `ChangeNotifier` + `InheritedNotifier` (`AppScope`).
- [x] Folder structure `core/ domain/ data/ application/ presentation/`.
- [x] gen-l10n: `lib/l10n/app_so.arb` (template), `app_ar.arb`, `app_en.arb`. **Somali is the default language.** Somali fallback delegates for Material/Cupertino/Widgets (issue I-5 confirmed: `so` is not shipped by `flutter_localizations`).
- [x] Design system: `AppColors` (light/dark), `AppSpacing`/`AppRadii`/`AppSizes`/`AppDurations`, `AppTypography` (incl. Arabic style, line-height 2.0), `AppTheme` (all component themes).
- [x] Reusable components: `AppButton`, `AppCard`, `AppTopBar`, `PageHeader`, `AppNavigationBar`, `StepProgressIndicator`, `LanguageSelector`, `CategoryTile`, `GenderOptionCard`, `ArabicText`, `SourceChip`, `DraftBadge`, `NoteBox`, `EmptyState`, `IllustrationFrame`, `IconBadge`, `SectionHeader`, `PageBody`, `AppLogo` (vector).
- [x] Screens: Splash (fade/scale), Home (Guide tab), Male/Female bottom sheet, Category overview, Step viewer, Duas tab (inline, no detail screen), Settings tab (language, theme, text size, references, about/disclaimer sheet), References.
- [x] Native launch background colour (Android light/night, iOS storyboard); display name "Hagidda Janaasada" on Android and iOS; pubspec description.
- [x] Release content gate: only `approved` content shown; debug builds (or `--dart-define=SHOW_DRAFT_CONTENT=true` reviewer builds) show a clearly marked, **non-religious** layout sample.
- [x] Template counter test replaced with 23 tests (3 languages × 4 screen sizes overflow checks, large text, RTL, navigation, gender logic, content gate).
- [x] `flutter analyze`: no issues. `flutter test`: 23/23 pass. Visual check of every screen in Somali, Arabic (RTL) and English, light and dark, via a web build.

**Deferred / not done in Phase 2**
- [x] `git init` — done after Phase 3 (GitHub `ahmedgureey/janaazaapp`).
- [ ] Application ID still `com.example.hagahajanazada` — awaiting decision.
- [ ] Bundled Arabic font (Amiri / Noto Naskh Arabic) — needs a font file download approval; system Arabic fonts used meanwhile.
- [ ] Removal of `web/` and `windows/` — awaiting decision (web was useful for visual review).
- [ ] Android/iOS native builds not verified in Phase 2 (correction: an Android SDK does exist at `D:\android-toolchain\sdk`; Android builds were attempted in Phase 6. iOS needs macOS).
- [x] App launcher icons — generated from the logo in Phase 6.
- [ ] "Continue where you left off" — **never implemented** (deferred in Phases 3, 5 and 6; listed as P3 in `RELEASE_BLOCKERS.md`).
- [ ] Reference design and existing brand colours were not provided; a calm green/sand palette was chosen and can be swapped in `app_colors.dart`.

**Exit:** app launches, language switch works live, Arabic mirrors correctly. ✅ (verified on web build + widget tests)

## Phase 3 — Islamic content management & verification ✅ (completed 2026-11-26, awaiting approval)
Goal: structured, sourced, trilingual content with a verification workflow, connected to the screens.

**Done**
- [x] Audit: no religious content existed before; the Phase 2 placeholder sample was archived in `content_history/`.
- [x] Research and checking:
  - 50+ hadith references read on sunnah.com, each with its number, grade and exact Arabic;
  - Qur'an text fetched from the Quran.com API;
  - school positions taken from Bidayat al-Mujtahid, Dar al-Ifta, IslamQA and Ibn Baz.
- [x] Content pack `2026.11.26-1` (schema v2), covering 5 categories:
  - 36 step records and 8 duas;
  - 13 sources and 97 distinct references;
  - male/female variants only where the sources differ.
- [x] Data model with every required field: IDs, translations, original text, classification, source, URL, grade, differences, illustration ID, status, reviewers, versions and dates.
- [x] `ContentRepository.loadBundled()` reads the JSON offline. The male/female question is now derived from the content.
- [x] `ContentValidator`: duplicate IDs, translations, ordering, sources and grades, and the reviewer rules for verified/approved.
- [x] Screens show:
  - status and classification tags;
  - the original Arabic text block;
  - graded references;
  - a collapsible "Differences of scholarly opinion" panel;
  - the review banner;
  - a references screen listing every citation with its link;
  - the content version in Settings.
- [x] Docs: `ISLAMIC_CONTENT_AUDIT.md`, `ISLAMIC_SOURCES.md`, `CONTENT_VERIFICATION_REPORT.md`, `SCHOLAR_REVIEW_CHECKLIST.md`; `DATA_MODEL.md` updated.
- [x] `flutter analyze`: no issues. `flutter test`: 39/39 pass (15 content-validation tests, 24 widget tests).

**Not done / carried forward**
- [ ] **No item is verified or approved.** Store builds show "Content under review" until scholars approve (see `SCHOLAR_REVIEW_CHECKLIST.md`).
- [ ] 8 items remain `draft` (see `CONTENT_VERIFICATION_REPORT.md` §2).
- [ ] Missing topics that need scholar input: tayammum, damaged bodies, infants, prayer in absentia, night or sea burial, transport abroad, mourning.
- [ ] The 6 dorar.net references need to be read in full.
- [ ] Progress persistence ("Continue where you left off") — **not implemented** (see `RELEASE_BLOCKERS.md`).
- [ ] Spreadsheet → JSON tool for content authors (optional).

**Exit:** content is structured, sourced and connected; nothing unapproved reaches store users. ✅

## Phase 4 — Educational illustrations ✅ (completed 2026-11-26, awaiting approval)
Goal: a consistent, respectful visual system connected to the steps.

**Done**
- [x] Visual audit: no image assets existed before; 36 placeholder IDs (`ILLUSTRATION_GUIDELINES.md` §1).
- [x] 22 original symbolic SVG diagrams (~31 KB total, largest 3 KB) for ghusl, kafan, prayer and burial steps:
  - the deceased is always a covered form;
  - no faces and no text inside the images.
- [x] Generator `tool/illustrations/generate.js` is the single source for the SVGs, `illustrations.json`, `ASSET_MANIFEST.json` and `ILLUSTRATION_PROMPTS.md`.
- [x] `flutter_svg` added (the only new dependency). Illustration folders are registered in `pubspec.yaml`.
- [x] `Illustration` model and `ContentRepository.illustrationFor()`. Store builds show an illustration only if both it and its step are approved.
- [x] `IllustrationFrame`:
  - 16:9, no stretching or cropping;
  - localized caption and screen-reader description;
  - "Illustration not approved" tag;
  - graceful fallback when an asset is missing.
- [x] Docs: `ILLUSTRATION_GUIDELINES.md`, `ILLUSTRATION_PROMPTS.md`, `ASSET_MANIFEST.json`, `VISUAL_REVIEW_CHECKLIST.md`.
- [x] `flutter analyze`: no issues. `flutter test`: 52/52 pass (9 new illustration tests, 4 new widget tests).

**Not done / carried forward**
- [ ] **No illustration is approved.** Review it using `VISUAL_REVIEW_CHECKLIST.md`, and only after its step is approved.
- [ ] 14 steps have no illustration (by design, informational); topics not yet in the content (drying, tying, tayammum, infants) are not drawn.
- [ ] No raster art was generated. Production prompts are ready for a commissioned illustrator or image model.
- [ ] Scholar approval of the content (`SCHOLAR_REVIEW_CHECKLIST.md`) and Somali translation review: still pending (owner-led).
- [ ] Bundle an Arabic font and proof-read tashkeel on real Android/iOS devices.

**Exit:** every illustrated step has a matching, captioned, accessible diagram; nothing unapproved reaches store users. ✅

## Phase 5 — Offline-first architecture & content sync ✅ (completed 2026-11-27, awaiting approval)
Goal: keep everything offline and add a safe, optional update channel.

**Done**
- [x] Audit: the app was already fully offline (bundled JSON + SharedPreferences, no network code). Architecture kept; **no SQLite** (not justified for ~200 KB of read-only content).
- [x] `ContentStore`: versioned packs on device, atomic `active.json` swap, one previous pack kept, rollback, staging clean-up.
- [x] `ContentLoader`: offline startup — valid downloaded pack → otherwise roll back → otherwise bundled content. No network at startup.
- [x] `ContentSyncService` (HTTPS GET, static host):
  - checks manifest, schema, publication flag and app version;
  - verifies size and SHA-256 of every file;
  - runs the validator and requires every item to be approved;
  - checks illustrations and rejects unsafe paths;
  - downloads only changed files; stages, then activates atomically.
- [x] `ContentUpdateController` and a Settings section (3 languages):
  - automatic updates (on/off), Check now, content version and origin, last successful update, status, clear status;
  - automatic check at most once per 24 h, after the first frame;
  - automatic updates apply on next launch, manual checks apply immediately.
- [x] `tool/publish/build_pack.js`: builds an upload-ready pack and **refuses** anything not scholar-approved (verified: it currently reports 72 problems: all 66 items are unapproved, plus 6 unchecked Dorar references).
- [x] Supabase design (`backend/supabase/schema.sql`, RLS roles editor/scholar/publisher) — **not deployed**.
- [x] New dependencies: `http`, `crypto`, `path_provider`. Android `INTERNET` permission added (optional updates only).
- [x] Docs: `OFFLINE_ARCHITECTURE.md`, `DATABASE_SCHEMA.md`, `BACKEND_ARCHITECTURE.md`, `CONTENT_SYNC.md`, `SECURITY_GUIDELINES.md`, `OFFLINE_TEST_REPORT.md`.
- [x] `flutter analyze`: no issues. `flutter test`: 87/87 pass (35 new).

**Not done / needs approval**
- [ ] Choose and set up a host (Supabase or GitHub Pages) — no URL is compiled in, so updates show "not set up".
- [ ] Device tests (real airplane mode, slow network, iOS) — no phone, emulator image or Mac on this machine (an Android SDK does exist; Android release builds were made in Phase 6).
- [ ] Optional manifest signing (Ed25519) for defence against a compromised publisher account.
- [ ] Nothing can be published until scholars approve the content.

**Exit:** essential content never needs the internet; a corrupted, unapproved or interrupted update can never replace working content. ✅

## Phase 6 — Testing, optimization & production release preparation ✅ engineering done — release status: **NOT READY FOR RELEASE**
(completed 2026-11-27; replaces the earlier "Phase 6 polish" and "Phase 7 release" plans)

**Done**
- [x] Full audit; 13 issues found and fixed (`BUG_FIX_REPORT.md`): WCAG contrast, unlabelled radios, card semantics, 48 px touch targets, in-app privacy policy, release signing setup, two build failures in this environment, icons, an unused dependency, the iOS bundle name.
- [x] Accessibility guideline tests (tap targets, labels, contrast) in 3 languages; localization parity and persistence tests; release-config tests; integration test scaffold. **101/101 tests pass**; analyze clean.
- [x] Icons generated from the logo (Android, iOS RGB/no-alpha, Play 512, App Store 1024).
- [x] **Android release APK and AAB built**: target SDK 36, 16 KB aligned. **Debug-signed** (no release key yet).
- [x] iOS configuration prepared (cannot build on Windows).
- [x] Store requirements checked against official Google and Apple docs (2026-11-27).
- [x] Docs: `FINAL_AUDIT_REPORT.md`, `QA_TEST_REPORT.md`, `BUG_FIX_REPORT.md`, `PERFORMANCE_REPORT.md`, `SECURITY_AUDIT.md`, `PRIVACY_POLICY.md`, `ANDROID_RELEASE_GUIDE.md`, `IOS_RELEASE_GUIDE.md`, `STORE_LISTING.md`, `RELEASE_CHECKLIST.md`, `CHANGELOG.md`, `README.md`.

**Release blockers (owner / scholars)**
- [ ] Scholar approval of content (0/36 steps, 0/8 duas, 0/22 illustrations approved).
- [ ] Final application / bundle ID (currently `com.example`).
- [ ] Upload keystore and `key.properties`.
- [ ] On-device QA (Android, iPhone, airplane mode, TalkBack/VoiceOver); iOS build on macOS.
- [ ] Privacy policy URL, support email, screenshots, store forms; Play closed test (12 testers × 14 days).
- [ ] Owner's explicit approval to publish.

---

## Status of all phases (2026-11-27)

| Phase | Engineering | Approval / external dependency |
|---|---|---|
| 1 Audit & architecture | ✅ | Decisions partly open (app ID, madhhab policy, host) |
| 2 Design system & screens | ✅ | Reference design never provided; Somali UI wording to be reviewed |
| 3 Islamic content | ✅ structured and referenced | ❌ **0 items scholar-approved** |
| 4 Illustrations | ✅ 22 SVGs | ❌ 0 approved (each needs its step approved first) |
| 5 Offline & sync | ✅ | Host not chosen; nothing deployed |
| 6 QA & release prep | ✅ builds produced (debug-signed) | ❌ Blockers above → **NOT READY FOR RELEASE** |
| Independent audit | ✅ 15 code defects fixed with tests (112 tests); docs corrected | ❌ **NO GO**, 5 P0 blockers (`RELEASE_BLOCKERS.md`); score 63/100 (`PRODUCTION_READINESS_SCORECARD.md`) |

---

## Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Unverified or incorrect religious content shipped | **Critical** — harms users' worship and trust | Approval status + release gate + named reviewer; I never author rulings. |
| Somali not supported by `flutter_localizations` | Crash or mixed-language widgets | Fallback delegate (Phase 2), tested. |
| Arabic diacritics render poorly on some devices | Misreading of duas | Bundle an Arabic font and test on devices — **still open** (system fonts used). |
| Translation inconsistency across 3 languages | Confusing guidance | Single record holds all 3 translations; validator flags gaps. |
| Tampered online content | Altered religious text | Checksums, optional signature, bundled fallback, updates opt-in. |
| Scope creep (accounts, analytics, Q&A) | Delay, privacy issues | Explicitly out of scope in `REQUIREMENTS.md`. |
| No version control | Lost work | Resolved: git + GitHub since Phase 3. |
| App-store rejection (com.example ID, missing privacy policy) | Release delay | Privacy policy fixed in Phase 6; **the `com.example` ID is still open (P0)**. |

## 7. Decisions needed before Phase 2
1. Official app name spelling + application/bundle ID (e.g. `so.<org>.hagiddajanaasada`).
2. Madhhab basis (proposed: Shafi'i) and how differences are displayed.
3. Reviewing scholar(s) and approval record format.
4. Online updates at v1.0: yes / later? Host?
5. State management: `provider` (recommended, simplest) / Riverpod / none.
6. Initialize git now? Remove `web/` and `windows/`?
7. Include transliteration for duas?
8. Include optional `preparation` category?
9. Default first-launch language.
