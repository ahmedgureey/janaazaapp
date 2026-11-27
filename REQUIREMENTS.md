# Hagidda Janaasada — Requirements

> **Implementation status (independent audit, 2026-11-27).** This document is the original Phase 1 plan. What was actually built:
> - **Implemented:** FR-1, FR-2, FR-3, FR-5, FR-6, FR-7, FR-8, FR-10, FR-11, FR-13; NFR-1, NFR-7, NFR-9, NFR-10.
> - **Partial:**
>   - FR-4: no transliteration; the meaning is hidden in the Arabic UI.
>   - FR-9: no first-launch language chooser; Somali is the default by the owner's request.
>   - FR-12: next, previous and progress work; **no "continue where you left off"**.
>   - FR-14: built but dormant, since no update URL is set; once a URL is set, auto-check defaults to on.
>   - FR-15: the disclaimer appears only in Settings → About.
>   - NFR-2: minSdk is 24, not 21.
>   - NFR-3: the splash is a 1.05 s Dart animation, not the native screen only.
>   - NFR-4: the universal APK is 52.5 MB; per-device APKs are about 17–21 MB.
>   - NFR-5: guideline tests exist; there has been no real TalkBack or VoiceOver test.
>   - NFR-6: `INTERNET` is always declared.
>   - NFR-8: sources are complete; **0 items scholar-approved**.
> - **Decisions taken since:** no state-management package (`ChangeNotifier` + `InheritedNotifier`); git and GitHub are in use; Somali default; a `preparation` category was added; no transliteration; no Arabic font bundled yet.
> - **Current status:** `FINAL_INDEPENDENT_AUDIT.md` and `RELEASE_BLOCKERS.md`.


> Phase 1 deliverable. Status: **Draft for approval**. Date: 2026-11-26.
> Legend: **[EXISTING]** = present in the codebase today · **[PROPOSED]** = to be built · **[DECISION]** = needs owner approval.

---

## 1. Audit of the existing project

### 1.1 What exists today

| Area | Finding |
|---|---|
| Project | Flutter app `hagahajanazada` created with `flutter create`. Flutter 3.47.7 stable, Dart SDK `^3.13.5`. |
| Source code | **Only the default counter template** (`lib/main.dart`, 122 lines: `MyApp`, `MyHomePage`, `_counter`). No app-specific code. |
| Screens | None (template demo page only). |
| Navigation | None. |
| Religious content | **None.** No text, translations, duas, references or illustrations exist. |
| Translations / l10n | None. No `flutter_localizations`, no ARB files, no RTL handling. |
| Assets | None. No `assets/` folder, no fonts, no images. |
| Dependencies | `cupertino_icons` only (+ `flutter_lints`, `flutter_test` dev). Nothing unnecessary. |
| Tests | Default "Counter increments" widget test (`test/widget_test.dart`). |
| Platforms | `android/`, `ios/`, `web/`, `windows/` folders. |
| Android ID | `com.example.hagahajanazada`, label `hagahajanazada`, default launcher icons. |
| iOS ID | `com.example.hagahajanazada`, display name `Hagahajanazada`, deployment target iOS 15.0, default icons. |
| Version control | `D:\JanaazApp` is **not a git repository**. |

### 1.2 Features that must be preserved
None functionally — the app has no features yet. Preserve: the Flutter project scaffold, platform folders for Android/iOS, the package name `hagahajanazada` (unless renamed by decision), and lint configuration.

### 1.3 Issues, risks and weaknesses found

| # | Severity | Issue | Recommendation |
|---|---|---|---|
| I-1 | High | Application ID is `com.example.*` — Google Play and the App Store reject/flag `com.example`. | Choose a real reverse-domain ID before first release **[DECISION]**. |
| I-2 | High | No version control. Any mistake in later phases cannot be rolled back. | `git init` + first commit before Phase 2 (I will not do this without approval). |
| I-3 | Medium | Name inconsistency: requested name "Hagidda Janaasada", project is `hagahajanazada`, iOS shows "Hagahajanazada", Android shows lowercase "hagahajanazada". | Confirm the official Somali spelling of the app name **[DECISION]**; set display names per platform. |
| I-4 | Medium | `web/` and `windows/` platforms are present but not in scope (Android + iOS only). They add build surface and confusion. | Keep for now (rule: no deletion); recommend removal in Phase 2 after approval. |
| I-5 | Medium | **Somali (`so`) is not among the locales shipped by `flutter_localizations`** for Material/Cupertino widgets (to be re-verified against the installed SDK in Phase 2). Without a fallback, the app may throw or show English widget labels when Somali is selected. | Add a small fallback `LocalizationsDelegate` that serves English Material/Cupertino strings for `so` while app strings remain Somali. |
| I-6 | Medium | No Arabic font bundled. System fonts render Qur'anic/dua text with inconsistent quality and may lack diacritics (tashkeel) support on some Android devices. | Bundle an OFL-licensed Arabic font (e.g. Amiri or Noto Naskh Arabic) as an asset — **not** downloaded at runtime. |
| I-7 | Low | `pubspec.yaml` description is "A new Flutter project."; README is the template README. | Update in Phase 2. |
| I-8 | Low | Template widget test will break once `main.dart` is replaced. | Replace with real tests in Phase 2. |
| I-9 | Info | `android/local.properties` and `ios/Flutter/ephemeral/` are machine-specific; they are already covered by the generated `.gitignore` files. | No action beyond using git. |
| I-10 | **Critical (content)** | There is no verified religious content. The app cannot be released until content is supplied and approved by qualified scholars. | Content pipeline with an approval status field (see `DATA_MODEL.md`). I will **not** author rulings. |

---

## 2. Product scope

### 2.1 Purpose
A free, offline-first mobile guide that walks a family member or community volunteer step by step through Islamic funeral procedures for a deceased man or woman, in Somali, Arabic and English.

### 2.2 Target users
- Family members with no prior experience, often under emotional stress.
- Mosque volunteers / community washers (ghassāl).
- Somali diaspora users who may prefer English, and Arabic readers.

### 2.3 Out of scope
- Login, registration, user accounts, profiles **(explicitly excluded)**.
- Analytics, ads, tracking, social features.
- Fatwa / Q&A, chat, scholar contact.
- Inheritance calculation, will (wasiyya) tools — possible future features only.
- Web and desktop builds.

---

## 3. Functional requirements

| ID | Requirement | Status |
|---|---|---|
| FR-1 | **Ghusl (washing)** guidance as ordered steps, with gender-specific variants where religiously appropriate (e.g. who may wash whom). | PROPOSED |
| FR-2 | **Kafan (shrouding)** guidance — separate male and female procedures (number/type of cloths, order). | PROPOSED |
| FR-3 | **Salat al-Janazah** guidance — takbirat, what is recited after each, position of the imam relative to a male/female deceased. | PROPOSED |
| FR-4 | **Duas** — Arabic text with diacritics, transliteration (optional), Somali and English meaning, source. | PROPOSED |
| FR-5 | **Burial (dafn)** guidance — carrying, grave, placing, supplications at burial. | PROPOSED |
| FR-6 | Gender selection (male / female deceased) that filters steps; content marked `both` always shows. | PROPOSED |
| FR-7 | Every step shows its **source/reference**; a global References screen lists all sources. | PROPOSED |
| FR-8 | Optional **illustration** per step (respectful, non-figurative or abstracted per scholarly guidance) available offline. | PROPOSED |
| FR-9 | Language selection: Somali, Arabic, English. Chosen on first launch, changeable in Settings, persisted. | PROPOSED |
| FR-10 | Arabic UI is fully **RTL**; Somali/English LTR. Arabic religious text is always RTL, even inside LTR UI. | PROPOSED |
| FR-11 | Settings: language, text size, theme (light/dark/system), about, content version. | PROPOSED |
| FR-12 | Step progress: user can move next/previous and see "Step X of N"; resume where they left off (local only). | PROPOSED |
| FR-13 | **Only content with `approved` status is shown in release builds.** Draft/under-review content is visible only in debug builds, clearly watermarked. | PROPOSED |
| FR-14 | Optional online content update (download a newer approved content pack). Off by default until a hosting decision is made. | PROPOSED · **[DECISION]** |
| FR-15 | Disclaimer: the app is a guide; consult a local scholar/imam for specific situations. | PROPOSED |

## 4. Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-1 | **Offline-first:** 100 % of guidance, duas, references and illustrations bundled in the app; no network needed at any point. |
| NFR-2 | Android (minSdk = Flutter default, currently 21+) and iOS 15+. |
| NFR-3 | Cold start to Home < 2 s on a mid-range device; no artificial splash delay. |
| NFR-4 | App download size target < 25 MB (illustrations compressed, WebP/SVG). |
| NFR-5 | Accessibility: dynamic text scaling up to 200 %, screen-reader labels in all three languages, contrast WCAG AA. |
| NFR-6 | Privacy: no personal data collected; no permissions requested except `INTERNET` if FR-14 is enabled. |
| NFR-7 | Content is data, not code: adding/correcting a step must not require changing Dart code. |
| NFR-8 | Religious content integrity: every item traceable to a source and an approver; content packs checksum-verified. |
| NFR-9 | Calm, respectful visual design suitable for a bereavement context (no bright/celebratory styling, no sounds by default). |
| NFR-10 | Maintainability: lints pass, unit tests for content parsing/filtering, widget tests for the main flow. |

## 5. Architecture recommendation (summary)

Full details in `DATA_MODEL.md` and `IMPLEMENTATION_ROADMAP.md`.

- **Layered, feature-first structure:** `presentation` (screens/widgets) → `application` (controllers/state) → `domain` (models, pure logic) → `data` (repositories, JSON loading, preferences).
- **Content storage:** versioned **JSON content pack bundled in `assets/content/`**, parsed into immutable Dart models at startup. The data set is small (estimated a few hundred records), read-only and hierarchical — a database (SQLite/Isar/Hive) is **not** justified.
- **User preferences** (language, text size, theme, last step, chosen gender): `shared_preferences`.
- **UI string localization:** Flutter `gen-l10n` with ARB files (`app_so.arb`, `app_ar.arb`, `app_en.arb`).
- **State management:** keep it minimal — `ChangeNotifier`/`ValueNotifier` exposed through one lightweight package (`provider`) **[DECISION: provider vs. Riverpod vs. none]**.
- **Navigation:** Flutter `Navigator` with named routes (≈9 screens; `go_router` not required).
- **Backend:** **Not required.** Optional updates can be served as a static, signed JSON file from any static host (GitHub Pages / Firebase Hosting / S3). No database server, no auth. **Will not be connected without approval.**

### Planned dependencies (minimal)
| Package | Why | Phase |
|---|---|---|
| `flutter_localizations` (SDK) | RTL + localized widgets | 2 |
| `intl` | required by gen-l10n | 2 |
| `shared_preferences` | persist settings | 2 |
| `provider` *(or chosen alternative)* | state wiring | 2 |
| `flutter_svg` *(only if illustrations are SVG)* | illustrations | 3 |
| `http` + `crypto` *(only if FR-14 approved)* | content update + checksum | 5 |

## 6. Assumptions
- A-1: Religious content (Somali, Arabic, English) and sources will be provided or approved by the owner and qualified scholars; I only structure and display it.
- A-2: The default fiqh basis is **Shafi'i** (predominant in Somalia), with notes where other madhhabs differ — **[DECISION]** to confirm.
- A-3: Illustrations will be abstract/diagrammatic (cloth layout, positions) rather than realistic depictions of the deceased — to be confirmed with scholars.
- A-4: Release targets Google Play and Apple App Store.
- A-5: Transliteration of duas (Latin script) is desirable for Somali/English readers — **[DECISION]**.

## 7. Unresolved decisions
1. Official app name spelling and bundle/application ID (I-1, I-3).
2. Madhhab basis and how differences of opinion are shown (A-2).
3. Who are the reviewing scholars and how approval is recorded (name, date, signature).
4. Is online content update wanted at v1.0, or postponed (FR-14)? If yes, which static host.
5. State-management package choice.
6. Illustration style and who produces them.
7. Include transliteration for duas?
8. Remove `web/` and `windows/` platform folders?
9. Default language on first launch (proposal: follow device locale if so/ar/en, otherwise Somali).
