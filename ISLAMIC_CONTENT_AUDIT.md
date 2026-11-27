# Islamic Content Audit — Hagidda Janaasada

> Phase 3 deliverable · 2026-11-26 · Content version `2026.11.26-1`
> **Status of all content: NOT approved.** Every item is `draft` or `pending_verification` and is hidden in store builds.

---

## 1. What existed before Phase 3

| Area | Finding |
|---|---|
| Religious content | **None.** The project had no Qur'anic text, hadith, rulings, translations or references. |
| Placeholder content | Phase 2 contained a debug-only *layout sample* (`lib/data/sample_content.dart`) with neutral text such as "Sample step 1" and no religious meaning. |
| Preservation | The sample was **moved, not deleted**, to `content_history/2026-11-26_phase2_layout_sample.dart.bak`. |

Because no religious content existed, there was nothing to correct, deduplicate or replace. The audit questions (§3) therefore apply to the **new Phase 3 drafts**.

## 2. What Phase 3 added

| Category | Steps (male view / female view) | Draft | Pending verification |
|---|---|---|---|
| At the time of death (`preparation`) | 6 / 6 | 0 | 6 |
| Washing (`ghusl`) | 6 / 7 | 2 | 6 |
| Shrouding (`kafan`) | 4 / 4 | 1 | 4 |
| Funeral prayer (`janazah`) | 7 / 7 | 3 | 5 |
| Burial (`burial`) | 8 / 8 | 1 | 8 |
| **Steps total** | **36 records** | **7** | **29** |
| Duas | 8 | 1 | 7 |
| Sources | 13 (8 Qur'an/hadith sources incl. Bulugh al-Maram, 5 fiqh references) | — | — |
| Distinct references cited | 97 | — | — |

Files: `assets/content/manifest.json`, `steps.json`, `duas.json`, `sources.json`.

## 3. Audit findings

### 3.1 Missing religious references
Every step and dua has at least one reference (the validator enforces this). However, some claims inside a step are **not yet backed by a checked source**:

| Item | Unsourced claim |
|---|---|
| `ghusl.privacy` | Covering the deceased's `awrah` during washing. The only hadith found (Abu Dawud 3140) is graded *da'if jiddan* (very weak), so it is not used. A fiqh reference is still needed. |
| `janazah.takbir2` | That the salah upon the Prophet ﷺ comes **after the 2nd takbir**. Bukhari 3370 gives only the general wording. |
| `janazah.takbir3` | That the dua for the deceased comes **after the 3rd takbir**, and that it is a *rukn*. |
| `preparation.debts` | That debts are paid before inheritance is divided. Qur'an 4:11–12 is not yet cited or checked. |
| `burial.lowering.male` | "Men carry this out". |
| `burial.lowering.female` | The preference that a mahram or husband lowers a woman. |
| `ghusl.who_washes.male`, `burial.family_food` | The original Arabic wording was not copied from the source page, so it was **omitted**. Only the number, grade and meaning were checked. |

### 3.2 Translations
- All 36 steps and 8 duas have Somali, Arabic and English text (enforced by the validator).
- **All three translations were written by the app team (AI-assisted), not by qualified translators.** The Somali in particular needs review by a native speaker with religious knowledge.
- Translations of Qur'an and hadith are **translations of meaning**. No copyrighted translation (e.g. Saheeh International) was copied.

### 3.3 Duplicated instructions
- **Shared steps are stored once** (`gender: both`) and appear in both the male and female views. A test confirms the shared steps appear in the same order in both views.
- Duas are stored once in `duas.json`. Steps refer to the Duas section in their text ("see Duas") instead of repeating the wording; there is no clickable link from a step to a dua. The one exception is `janazah.takbir2`, which shows the salah wording because no separate dua record exists for it.

### 3.4 Missing procedural steps (not yet covered)
These need scholar input before they can be written:
- Tayammum when water is unavailable or washing would harm the body.
- Washing a body that is damaged, burned or decomposed.
- Miscarried and stillborn infants: whether they are washed, shrouded and prayed over.
- Prayer in absentia (*salat al-gha'ib*) and praying at the grave.
- Burial at night, at prohibited times, or at sea.
- Transporting the body to another city or country, which is a common question in the diaspora.
- Condolence etiquette and the mourning (*ihdad*) period for a widow.
- What to avoid: wailing, and customs without a basis.

### 3.5 Differences between male and female procedures (implemented)

| Topic | Male | Female | Basis |
|---|---|---|---|
| Who washes | Men; a wife may wash her husband (agreed) | Women; a husband washing his wife is disputed (Hanafi: not permitted) | Abu Dawud 3141 (hasan); Bidayat al-Mujtahid |
| Hair | — | Three braids placed behind her | Bukhari 1263 |
| Shroud | Three sheets | Five pieces (majority). **The hadith is weak** (Abu Dawud 3157) | Bukhari 1264; schools |
| Imam's position | At the head | At the middle (positions differ by school) | Abu Dawud 3194; Bukhari 1332 |
| Lowering into the grave | From the foot end | The grave is screened with a cloth (agreed for women) | Abu Dawud 3211; Bukhari 1285 |
| Following the funeral | — | Women were discouraged; the schools differ | Bukhari 1278 |

The app shows the male/female selector only for categories whose content actually differs (ghusl, kafan, janazah, burial). It does not show it for `preparation`.

### 3.6 Unverified rulings
- **No ruling has been verified or approved by a human scholar.**
- The **classification** of each item (fard kifayah, wajib, sunnah, mustahabb, mubah, haram) was assigned by the research step and must be confirmed.
- The positions of the four schools come from Bidayat al-Mujtahid, Dar al-Ifta, IslamQA and Dorar. The Dorar entries were seen only as search extracts, and the validator flags them as "not checked".
- **Claims that were deliberately left out** because they could not be verified:
  - The Maliki "makruh" ruling on reciting al-Fatihah.
  - The Hanafi and Maliki age limits for washing children.
  - The Hanafi position on talqin after burial.

## 4. Safeguards now in the app
1. **Store builds show only `approved` content.** Today that means nothing, so screens say "Content under review".
2. **Reviewer builds** (debug, or `--dart-define=SHOW_DRAFT_CONTENT=true`) show:
   - draft and pending content, each with a status tag (e.g. *Sugaya hubin*);
   - a warning banner on Home and Duas;
   - `rejected` items never appear, even here.
3. **The validator blocks** `verified` or `approved` status unless:
   - a named human reviewer is recorded;
   - every reference has been checked against an online edition;
   - for `approved`, a reviewer has the role "scholar".
4. **Weak narrations** are shown with their grade (*Daciif / Weak*). An approved item cannot rely only on weak narrations.
