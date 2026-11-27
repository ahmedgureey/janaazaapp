# Content Verification Report — Hagidda Janaasada

> Phase 3 · 2026-11-26 · content version `2026.11.26-1` · schema version 2

## 1. Verification workflow

```
draft ──► pending_verification ──► verified ──► approved
   └──────────────┴──────────────────┴──► rejected
```

| Status | Meaning | Who sets it | Shown in store build? |
|---|---|---|---|
| `draft` | Written, but at least one claim is unsourced, weak or unconfirmed | App team | No |
| `pending_verification` | Every reference has been checked online and the item awaits a scholar | App team | No |
| `verified` | A named human reviewer has confirmed the sources and the translation | Human reviewer | No |
| `approved` | A **scholar** has approved the ruling and its presentation | Scholar | **Yes** |
| `rejected` | Withdrawn; kept for history | Reviewer | Never, not even in reviewer builds |

**Rules enforced by `ContentValidator` (run in `flutter test`):**
- `verified` and `approved` require at least one reviewer with a name, role and date.
- `approved` requires a reviewer whose role contains "scholar".
- `verified` and `approved` require every reference to have `checked_online: true`.
- A warning appears if an approved item relies on a da'if narration. A test fails if an approved item relies **only** on da'if narrations.
- Every step and dua needs at least one reference, and every hadith reference needs an authenticity grade.
- Source URLs must use https, and every `source_id` must exist in `sources.json`.
- Somali, Arabic and English must all be present for titles, descriptions, notes, translations and opinions.
- `original_text` and `arabic_text` must contain Arabic script.
- IDs must be unique across steps and duas.
- Step numbers must be unique within each (category, gender) view and must start at 1.

## 2. Current results

| Check | Result |
|---|---|
| JSON parses | ✅ |
| Validator errors | **0** |
| Validator warnings | **7**: 6 dorar references not read in full; 1 step with no classification (`ghusl.special_cases`, which covers exceptions) |
| Duplicate IDs | None |
| Missing translations | None |
| Step ordering | Valid. Male / female step counts: preparation 6/6, ghusl 6/7, kafan 4/4, janazah 7/7, burial 8/8 |
| Shared steps in the same order in both views | ✅ |
| Qur'an text equals the Quran.com API response | ✅ (byte-for-byte test) |
| Items `verified` or `approved` | **0**, by design |
| Store build shows content | **No.** It shows "Content under review" |

**Status counts:**
- Steps: 29 `pending_verification`, 7 `draft`.
- Duas: 7 `pending_verification`, 1 `draft`.

**Draft items and their reasons:**

| Id | Why draft |
|---|---|
| ghusl.who_washes.male | The original Arabic was omitted until it is copied verbatim from AD 3141 |
| ghusl.privacy | Covering the `awrah` has no checked source; AD 3140 is very weak |
| kafan.female | Its only hadith (AD 3157) is da'if; the item rests on the schools' positions |
| janazah.takbir2 | No checked source places the salah after the 2nd takbir |
| janazah.takbir3 | No checked source places the dua after the 3rd takbir; the rukn classification is unconfirmed |
| janazah.child | Athar of al-Hasan al-Basri, not a hadith of the Prophet; infant cases are not covered |
| burial.family_food | The original Arabic was omitted until it is copied verbatim from AD 3132 |
| dua.child | Athar; the Somali and English rendering of *farat* needs review |

## 3. Content file format

Each step in `assets/content/steps.json` carries every field the brief requires:

| Required field | JSON key |
|---|---|
| Unique ID | `id` |
| Category | `category` |
| Step number | `step_number` |
| Gender applicability | `gender` (`male` / `female` / `both`) |
| Somali, Arabic and English title and description | `title.{so,ar,en}`, `description.{so,ar,en}` |
| Original religious text | `original_text` |
| Religious classification | `classification` |
| Source name | `sources[].source_id` → `sources.json` |
| Source reference | `sources[].reference` |
| Source URL | `sources[].url` |
| Hadith authenticity | `sources[].authenticity` + `sources[].grader` |
| Jurisprudential differences | `differences.{summary, opinions[], sources[]}` |
| Illustration ID | `illustration_id` (placeholder IDs for Phase 4) |
| Verification status | `verification.status` |
| Reviewer information | `verification.reviewers[] {name, role, date}` |
| Content version | `content_version` (per item) + `manifest.content_version` |
| Last updated date | `last_updated` |

Duas use the same keys plus `context`, `arabic_text` and `translation`.

## 4. Version history and backup
- `content_history/2026-11-26_phase2_layout_sample.dart.bak` holds the Phase 2 placeholder sample (non-religious).
- `content_history/phase3_generator/` holds the one-time generator script and the raw Quran.com API responses used to create content `2026.11.26-1`.
- **From now on, the JSON files in `assets/content/` are the source of truth.** On every content change:
  1. bump `content_version` on the item and `manifest.content_version`;
  2. update `last_updated`;
  3. copy the previous JSON files to `content_history/<version>/`.
- The project is under git (GitHub `ahmedgureey/janaazaapp`); every content change is tracked in history (corrected 2026-11-27 by the independent audit).

## 5. How to approve an item (for the content owner)
1. The scholar reviews the item using `SCHOLAR_REVIEW_CHECKLIST.md`.
2. Edit the item in `assets/content/*.json`. For example:
   ```json
   "verification": {
     "status": "approved",
     "reviewers": [
       { "name": "Sheikh …", "role": "scholar", "date": "2026-12-10" },
       { "name": "…", "role": "somali translation reviewer", "date": "2026-12-09" }
     ]
   }
   ```
3. Run `flutter test`. The validator must report 0 errors.
4. Bump the versions as described in §4.
