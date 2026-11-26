# Illustration Guidelines — Hagidda Janaasada

> Phase 4 · 2026-11-26 · Generator: `tool/illustrations/generate.js` · Manifest: `ASSET_MANIFEST.json`

## 1. Visual asset inventory

**Before Phase 4:** the project had **no image assets** (no PNG, JPG, WebP or SVG files). Each of the 36 steps had only a placeholder `illustration_id`, and the app showed a category icon instead. There was nothing to keep, replace or deduplicate.

**After Phase 4:**

| Folder | Files | Steps illustrated |
|---|---|---|
| `assets/illustrations/ghusl/common/` | 3 | ghusl.privacy, ghusl.start_right_wudu, ghusl.odd_washes |
| `assets/illustrations/ghusl/female/` | 1 | ghusl.female_hair |
| `assets/illustrations/kafan/common/` | 3 | kafan.minimum, kafan.white, kafan.perfume |
| `assets/illustrations/kafan/male/` | 1 | kafan.male |
| `assets/illustrations/kafan/female/` | 1 | kafan.female |
| `assets/illustrations/prayer/` | 6 | janazah.position.male/female, janazah.takbir1–4 |
| `assets/illustrations/burial/` | 7 | burial.follow, grave, lowering.male/female, placing, soil, grave_shape |
| **Total** | **22 SVG, ~31 KB** | 22 of 36 steps |

- `ghusl/male/` was **not created**: no male-only washing step exists in the content.
- `icons/` was **not created**: the app uses Material icons and a vector logo drawn in code (`AppLogo`), so an empty or unused folder would only add clutter.

**Steps with no illustration (by design):**

| Group | Steps |
|---|---|
| At the time of death | preparation.talqin, close_eyes, cover_body, istirja, hasten, debts |
| Informational or ruling steps | ghusl.ruling, janazah.ruling, ghusl.special_cases, janazah.child |
| Guidance about people, not procedures | ghusl.who_washes.male/female, burial.after, burial.family_food |

For these steps the app shows the quiet category-icon placeholder.

**Requested subjects NOT illustrated, because the content does not cover them:**
- preparing the washing area beyond privacy;
- drying the body;
- tying the shroud;
- detailed "final wrapping".

These will be drawn only after scholars add and approve the steps (`SCHOLAR_REVIEW_CHECKLIST.md`).

## 2. Style

| Rule | Implementation |
|---|---|
| Clean, minimal, instructional | Flat vector shapes, 4 px outlines, no gradients or shadows |
| Soft neutral background | `#F1F7F4` (theme `green50`) on every canvas |
| Palette matches the app | outline `#1E5A4C`, accent `#7FC4AE`, sand `#B08D57`, cloth `#FFFFFF`, earth `#CDB792` |
| Consistent canvas | 640×360 viewBox (16:9), the same aspect ratio as the app's illustration frame |
| Consistent perspective | Plans and equipment shown **top-down**; graves and carrying shown **side or cross-section** |
| Consistent shapes | One shared covered form (`coveredTop` / `coveredSide`), one abstract person, one qiblah glyph, one arrow style |
| Arrows only where needed | Direction of action (start here, enter from the foot end, towards the qiblah, three handfuls) |
| No text in images | All words are in localized captions, so the same image works in Somali, Arabic and English |
| Counts without words | Dots show quantities (3 or 5 washes, 3 sheets, 5 pieces, 3 handfuls, 4 takbirs) |

## 3. Islamic respect and privacy (mandatory)
1. **The deceased is never drawn as a body.** It is always a smooth covered form (a head disc and a body capsule under cloth), with no contours.
2. **The awrah is never shown.** The washing diagram adds a second cloth over the middle.
3. No faces or facial features on anyone, living or deceased.
4. No nudity, blood, injuries, distress or dramatic imagery.
5. Where an action cannot be shown respectfully, a **symbolic diagram** is used instead, such as a takbir progress indicator or a qiblah glyph.
6. **No procedure appears in an illustration unless it is in the step text.** For example, the shroud diagrams show no ties, because tying is not in the content.
7. Where the schools differ, the illustration either shows the variants (humped vs. flat grave) or the step's "Differences" panel explains the difference (imam position).

## 4. Production rules
- **Source of truth:** `tool/illustrations/generate.js`. Edit it and run `node tool/illustrations/generate.js` from the project root. The script rewrites:
  - the SVGs;
  - `assets/illustrations/illustrations.json` (read by the app);
  - `ASSET_MANIFEST.json` (full documentation);
  - `ILLUSTRATION_PROMPTS.md`.
- **Future raster art** should use the prompts in `ILLUSTRATION_PROMPTS.md`: WebP, 1600×900, at most 120 KB. Save each file next to its SVG with the same id, then change `file` in the manifest. The app supports both SVG and raster files.
- **Never use random internet images** or unlicensed illustrations. Commissioned or AI-generated art must have its license and any tool or model terms recorded in `ASSET_MANIFEST.json`.
- **Approval:** an illustration has its own `status` and appears in store builds only when **both** the illustration and its step are `approved`.

## 5. Licensing
All 22 SVGs are **original work generated from code in this repository**. They contain no third-party images, fonts or clip-art. The license is the same as the app's code.

The prompts reference no artist or copyrighted style.

## 6. Accessibility and layout
- Every illustration has an accessibility description (`alt`) in all three languages. It is announced as an image by screen readers.
- Captions appear under the image in the user's language. In Arabic they are right-aligned automatically.
- The frame is fixed at 16:9 with `BoxFit.contain`, so images are never stretched or cropped, and the background colour hides any letterboxing.
- If an asset is missing or fails to load, the frame falls back to the category icon. No error is shown to the user.
