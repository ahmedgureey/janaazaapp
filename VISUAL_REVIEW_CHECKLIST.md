# Visual Review Checklist — Hagidda Janaasada

> For the scholar(s) and a design reviewer. **No illustration is approved yet.** All 22 are `draft` or `pending_verification` and appear only in reviewer builds, marked "Sawir lama ansixin / Illustration not approved".
> **How to review:** run `flutter run --dart-define=SHOW_DRAFT_CONTENT=true` and open each step, or open the SVG files in `assets/illustrations/`.

## A. Per-illustration checks

- [ ] **Religious accuracy:** the image shows only what the approved step text says, with nothing added.
- [ ] **Privacy:** the deceased is fully covered and no body contours, awrah, face or skin appear.
- [ ] **Respect:** nothing distressing, disrespectful or decorative.
- [ ] **Clarity:** a first-time user understands the action without reading.
- [ ] **Orientation:** direction cues are correct: right side, qiblah, foot end and head end.
- [ ] **Differences:** where the schools differ, the image does not imply that one view is the only one.
- [ ] **Caption (SO / AR / EN):** accurate and consistent with the step.
- [ ] **Accessibility description (SO / AR / EN):** describes the image correctly.
- [ ] **Decision:** approve, revise or reject. Record it in `tool/illustrations/generate.js` (`status`) and regenerate.

**An illustration may be approved only after its step is approved.**

## B. Items needing specific attention

| Illustration | Step status | What to check |
|---|---|---|
| `ghusl_privacy` | **draft** | Its step has no checked source for covering the awrah. Is the extra middle cloth appropriate? Is the screened area correct? |
| `ghusl_start_right_wudu` | pending | **Orientation:** the deceased lies on the back with the head at the left, so the right side is the **lower** half of the image. Are the wudu markers (face, hands, feet) acceptable? |
| `ghusl_odd_washes` | pending | Equipment shown: water, sidr leaves, camphor. Is anything missing or wrong? |
| `ghusl_female_hair` | pending | Three braids placed behind. Is the symbolic head acceptable? |
| `kafan_minimum` | pending | One cloth covering the whole body. The minority view (awrah only) is not drawn. |
| `kafan_male` | pending | Three layered sheets, no shirt or turban. The Hanafi description (izar, qamis, lifafah) is **not drawn**. Does it need a variant? |
| `kafan_female` | **draft** | Five pieces rest on a **da'if** hadith (AD 3157). Are the shapes of the izar, qamis and khimar acceptable? |
| `kafan_perfume` | pending | Shows perfuming in general; the ihram exception is only in the caption. |
| `janazah_position_male` / `_female` | pending | Shows the hadith position (head / middle). The Hanafi and Maliki positions are listed only in the step's "Differences" panel. Should variants be drawn? |
| `janazah_takbir1`–`4` | 2, 3 **draft** | A symbolic progress row only. No hand-raising is drawn, because the schools differ. |
| `burial_follow` | pending | Four carriers. Should women be absent from the drawing, given that the step discusses women following funerals? |
| `burial_grave` | pending | Lahd highlighted, shaqq muted. Is the niche on the qiblah side correct? |
| `burial_lowering_male` / `_female` | pending | Entry from the foot end. In the female version two figures hold a screening cloth: should they be marked as men or mahram? (The source is pending.) |
| `burial_placing` | pending | In cross-section, the form lies in the niche facing the qiblah, with bricks closing it. **Does the orientation read correctly?** |
| `burial_soil` | pending | Three handfuls from the head side. |
| `burial_grave_shape` | pending | Both humped and flat shapes shown at one hand-span. No building or plaster. |

## C. Design review (non-religious)
- [ ] The style is consistent across all 22 images: line weight, colours and perspective.
- [ ] The images are legible on a 320 px-wide phone.
- [ ] They are acceptable in dark mode. The illustrations keep their light background by design; is that acceptable?
- [ ] Decide whether commissioned raster art should replace any SVG, using `ILLUSTRATION_PROMPTS.md`.

## D. Missing illustrations (to create after content approval)
- **Steps that have no illustration yet** (see `ILLUSTRATION_GUIDELINES.md` §1). Decide which need one, e.g. `preparation.cover_body` or `preparation.close_eyes` (symbolic).
- **Topics not yet in the content:** preparing the washing area, drying, tying the shroud, tayammum, infants, carrying and transport rules.
