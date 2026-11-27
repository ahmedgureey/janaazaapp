# Hagidda Janaasada — Data Model

> **Implementation status (independent audit, 2026-11-27).** The body below is the Phase 1 plan; the implemented schema is version 2 (see the Phase 3 note and `DATABASE_SCHEMA.md`).
> **Dua (2026-11-27):** optional `arabic_text_female` and `translation_female` (so/ar/en) for duas whose wording differs for a female deceased.
> - **IDs:** descriptive, e.g. `ghusl.who_washes.male`, not `ghusl.m.003`.
> - **Categories:** an enum in code; there is no `categories.json`.
> - **Illustrations:** SVG, not WebP; no fonts are bundled.
> - **Preferences:** `locale`, `themeMode`, `textScale`, `lastGender` and `updates.*`; there is no `lastPosition` or `onboardingDone`.
> - **Step numbers:** ordering keys, and gaps are allowed.
> - **Reviewers:** recorded as `{name, role, date}`.


> **Phase 3 update (2026-11-26):** implemented as schema version 2 in `assets/content/*.json` and `lib/domain/models.dart`. Changes from the plan below: statuses are now `draft · pending_verification · verified · approved · rejected`; `body`→`description`, `arabicText`→`original_text`, `locator`→`reference`; added per-reference `url`, `authenticity`, `grader`, `checked_online`; added `differences {summary, opinions[school, opinion], sources}`, `reviewers[]`, `content_version`, `last_updated`; added category `preparation`; `step_number` is an ordering key (unique per gender view, gaps allowed). See CONTENT_VERIFICATION_REPORT.md §3 for the field map.

> Phase 1 deliverable. Status: **Draft for approval**.
> **Existing data: none.** The project has no content, models or storage. Everything below is **[PROPOSED]**.
> No religious rulings are authored here — examples use placeholder text (`<...>`) and must be replaced by verified content.

---

## 1. Storage decision

| Option | Verdict | Reason |
|---|---|---|
| **Bundled JSON assets** | ✅ **Recommended** | Content is small (est. 100–400 records), read-only, hierarchical and versioned as a whole. JSON is diffable, reviewable by non-developers, and needs no package. |
| SQLite (`sqflite`/`drift`) | ❌ Not now | Adds native deps and migrations for no query benefit. Reconsider only if full-text search over thousands of records is required. |
| Hive / Isar | ❌ | Same as above; Isar's maintenance status is a risk. |
| Remote DB (Firestore/Supabase) | ❌ | Violates offline-first by default, adds cost and privacy surface, unnecessary for static content. |
| `shared_preferences` | ✅ for settings only | Language, theme, text size, last position, chosen gender. |
| App documents dir (`path_provider`) | ⏳ Only if online updates are approved | Stores a downloaded content pack that overrides the bundled one. |

**Load order:** downloaded pack (if present, valid checksum, `schemaVersion` supported, `contentVersion` > bundled) → otherwise bundled pack. The bundled pack is always the safe fallback.

## 2. Files

```
assets/
  content/
    manifest.json        # pack metadata, versions, checksums
    categories.json
    steps.json           # all guidance steps, all categories
    duas.json
    sources.json
  illustrations/
    ghusl_male_03.webp   # referenced by illustrationId
  fonts/
    Amiri-Regular.ttf    # or Noto Naskh Arabic (OFL)
lib/l10n/
  app_so.arb  app_ar.arb  app_en.arb   # UI strings only (buttons, labels)
```

Separation: **UI strings** (fixed, part of code) live in ARB files; **religious content** (changeable, needs approval) lives in JSON. Never mix them.

## 3. Entities

### 3.1 `LocalizedText`
Used for every translatable field.

| Field | Type | Required | Notes |
|---|---|---|---|
| `so` | string | yes for release | Somali |
| `ar` | string | yes for release | Arabic |
| `en` | string | yes for release | English |

Fallback when a language is missing: `so → en → ar` for Somali UI; `en → so → ar` for English; `ar → en → so` for Arabic. A missing translation is shown with a "translation pending" badge in debug builds and blocks approval.

### 3.2 `GuidanceStep` (core entity — covers all requested fields)

| Field | Type | Required | Description |
|---|---|---|---|
| `id` | string | ✅ | **Unique, stable, never reused.** Format `<category>.<gender>.<nnn>` e.g. `ghusl.m.003`, `kafan.f.002`, `janazah.b.004` (`m` male, `f` female, `b` both). |
| `category` | enum | ✅ | `preparation` · `ghusl` · `kafan` · `janazah` · `burial` |
| `stepNumber` | int | ✅ | Order within category **and** gender view (1-based). |
| `gender` | enum | ✅ | `male` · `female` · `both` |
| `title` | LocalizedText | ✅ | Short heading. |
| `body` | LocalizedText | ✅ | Instruction text (plain text + minimal markdown: bold, lists). |
| `arabicText` | string? | — | Qur'an/hadith/dua wording in Arabic with tashkeel, displayed RTL in the Arabic font regardless of UI language. |
| `transliteration` | string? | — | Latin transliteration — **[DECISION]**. |
| `notes` | LocalizedText? | — | Differences of opinion, cautions, "if X then Y". |
| `ruling` | enum? | — | `fard` · `wajib` · `sunnah` · `mustahabb` · `makruh` · `haram` — **only if supplied by reviewer**. |
| `duaIds` | string[] | — | Links to `Dua` records shown inline. |
| `sourceRefs` | SourceRef[] | ✅ (≥ 1 for release) | References backing this step. |
| `illustrationId` | string? | — | File name under `assets/illustrations/`. |
| `illustrationAlt` | LocalizedText? | if illustration | Screen-reader description. |
| `verification` | Verification | ✅ | See 3.6. |
| `revision` | int | ✅ | Incremented on every content change. |

**Gender filtering rule:** view for *male* = steps where `gender ∈ {male, both}`, sorted by `stepNumber`. Same for *female*. Validation ensures each (category, gender view) has contiguous step numbers with no duplicates.

### 3.3 `Category`

| Field | Type | Notes |
|---|---|---|
| `id` | enum key | `ghusl` etc. |
| `order` | int | Home ordering |
| `title`, `summary` | LocalizedText | |
| `icon` | string | Material icon name or asset |
| `hasGenderVariants` | bool | Controls whether the Male/Female sheet appears |
| `verification` | Verification | |

### 3.4 `Dua`

| Field | Type | Notes |
|---|---|---|
| `id` | string | e.g. `dua.janazah.after_third_takbir.m` |
| `context` | enum | `at_death` · `janazah_prayer` · `burial` · `after_burial` · `family_condolence` |
| `gender` | enum | `male` · `female` · `both` (Arabic pronoun forms differ: *lahu/lahā*) |
| `arabicText` | string | with tashkeel |
| `transliteration` | string? | |
| `translation` | LocalizedText | meaning |
| `sourceRefs` | SourceRef[] | |
| `verification` | Verification | |

### 3.5 `Source` and `SourceRef`

`Source` (in `sources.json`, defined once):

| Field | Type | Example (format only) |
|---|---|---|
| `id` | string | `muslim`, `quran`, `minhaj_talibin` |
| `type` | enum | `quran` · `hadith` · `fiqh_book` · `scholar_review` · `other` |
| `title` | LocalizedText | |
| `author` | string? | |
| `edition` | string? | publisher / year / numbering system |
| `url` | string? | optional, informational only |

`SourceRef` (inside a step or dua):

| Field | Type | Example |
|---|---|---|
| `sourceId` | string | `muslim` |
| `locator` | string | `"Book <x>, Hadith <n>"` / `"Surah <n>:<ayah>"` / `"Vol <v>, p. <p>"` |
| `grading` | string? | e.g. hadith authenticity grading, if provided by reviewer |

### 3.6 `Verification`

| Field | Type | Notes |
|---|---|---|
| `status` | enum | `draft` → `under_review` → `approved` · `rejected` · `needs_revision` |
| `reviewedBy` | string? | reviewer name/ID (required when `approved`) |
| `reviewedAt` | date? | ISO-8601 (required when `approved`) |
| `madhhab` | string? | basis, e.g. `shafii` |
| `comment` | string? | reviewer note (not shown to end users) |

**Release gate:** release builds display only `status == approved`. A build-time/test-time validator fails if an approved item lacks `reviewedBy`, `reviewedAt`, any of `so/ar/en`, or at least one `sourceRef`.

### 3.7 `ContentManifest`

```json
{
  "schemaVersion": 1,
  "contentVersion": "2026.12.01-1",
  "generatedAt": "2026-12-01T00:00:00Z",
  "minAppVersion": "1.0.0",
  "files": {
    "categories.json": { "sha256": "<hash>" },
    "steps.json":      { "sha256": "<hash>" },
    "duas.json":       { "sha256": "<hash>" },
    "sources.json":    { "sha256": "<hash>" }
  }
}
```

### 3.8 `UserPreferences` (local only, `shared_preferences`)

| Key | Type | Default |
|---|---|---|
| `locale` | `so`/`ar`/`en` | device locale if supported, else `so` **[DECISION]** |
| `themeMode` | `system`/`light`/`dark` | `system` |
| `textScale` | double | 1.0 |
| `lastGender` | `male`/`female`? | null |
| `lastPosition` | `{category, gender, stepId}`? | null |
| `onboardingDone` | bool | false |

No personal data about the deceased or the user is stored.

## 4. Example record (structure only — placeholder content)

```json
{
  "id": "ghusl.f.003",
  "category": "ghusl",
  "stepNumber": 3,
  "gender": "female",
  "title": { "so": "<Somali title>", "ar": "<عنوان>", "en": "<English title>" },
  "body":  { "so": "<verified Somali text>", "ar": "<نص عربي موثق>", "en": "<verified English text>" },
  "arabicText": null,
  "notes": null,
  "duaIds": [],
  "sourceRefs": [{ "sourceId": "<source id>", "locator": "<locator>" }],
  "illustrationId": "ghusl_female_03.webp",
  "illustrationAlt": { "so": "<…>", "ar": "<…>", "en": "<…>" },
  "verification": { "status": "draft", "reviewedBy": null, "reviewedAt": null, "madhhab": "shafii" },
  "revision": 1
}
```

## 5. Dart layer mapping

```
lib/
  core/            theme, l10n setup, constants, RTL helpers
  domain/          GuidanceStep, Category, Dua, Source, Verification (immutable classes, enums)
                   ContentFilter (gender/category/approval logic — pure, unit-tested)
  data/            ContentRepository  (loads + validates JSON, chooses bundled vs downloaded)
                   PreferencesRepository (shared_preferences wrapper)
                   ContentUpdateService (only if FR-14 approved)
  application/     SettingsController, ContentController, ProgressController (ChangeNotifier)
  presentation/    screens/, widgets/ (StepCard, ArabicText, SourceChip, GenderToggle…)
```

Models are hand-written with `fromJson` factories (no `json_serializable`/`freezed` code generation — avoids build_runner for a small model set). **[DECISION]** if you prefer codegen.

## 6. Content authoring workflow (proposed)
1. Owner/translators fill a spreadsheet (one row per step, columns = fields above).
2. A small script converts it to the JSON files (can be added in Phase 3).
3. Scholar reviews; status set to `approved` with name/date.
4. Validator test runs (`flutter test`) — must pass before a release build.
5. Content version bumped in `manifest.json`.
