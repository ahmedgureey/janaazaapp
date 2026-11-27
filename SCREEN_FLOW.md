# Hagidda Janaasada — Screen Flow

> **Implementation status (independent audit, 2026-11-27).** This is the original Phase 1 plan. Differences in the built app:
> - **Language:** there is no first-launch language screen (Somali default); the language is changed in Settings.
> - **Home:** there is no "Continue" card.
> - **Duas:** shown as full inline cards; there is no separate Dua Detail screen.
> - **Gender choice:** remembered across restarts, not just for the session. It can be changed from the category overview, not from inside the step viewer.
> - **Navigation:** a bottom navigation bar with Guide, Duas and Settings.
> - **Settings:** added a content-updates section and a privacy policy entry.
> - **Navigation update (2026-11-27):** References open from Home (removed from Settings); a step and its stage list link to the dua from the same hadith; the last step offers the next stage and "Finish" returns to Home; system Back on Duas/Settings returns to the Guide tab. See NAVIGATION_OPTIMIZATION_REPORT.md.
> - **Splash:** a short Dart animation (about 1.05 s).


> Phase 1 deliverable. Status: **Draft for approval**.
> **Existing screens: none** — the project contains only the Flutter counter demo page (`MyHomePage`), which will be replaced. Every screen below is **[PROPOSED]**.

---

## 1. Design principles
- **Few taps under stress:** any guidance step reachable in ≤ 3 taps from Home.
- **No duplicated screens:** one reusable step viewer for all categories; one language picker reused at first launch and in Settings.
- **Gender asked only where it matters**, then remembered for the session.
- **Offline always:** no screen ever waits on the network.

## 2. Flow diagram

```mermaid
flowchart TD
    S[Splash<br/>native launch screen] --> FL{First launch?}
    FL -- yes --> L[Language Selection]
    FL -- no --> H[Home]
    L --> H

    H --> G{Category is<br/>gender-specific?}
    G -- yes, gender not yet chosen --> MF[Male / Female Selection<br/>bottom sheet]
    MF --> C
    G -- no / already chosen --> C[Category Overview<br/>list of steps]
    C --> SV[Step Viewer<br/>step N of M]
    SV -->|next / previous| SV
    SV -->|source chip| R[References & Sources]

    H --> D[Duas]
    D --> DD[Dua Detail]
    H --> ST[Settings]
    ST --> L
    ST --> R
    ST --> AB[About & Disclaimer]
```

## 3. Screen inventory

| # | Screen | Requested? | Recommendation | Notes |
|---|---|---|---|---|
| 1 | Splash | Yes | **Native launch screen only** (Android `launch_background`, iOS `LaunchScreen.storyboard`), no Dart splash page with a timer. | Content JSON loads in < 300 ms; an artificial delay wastes users' time. |
| 2 | Language Selection | Yes | Full screen on first launch; same widget opened from Settings. | Three large buttons, each labelled in its own language: *Soomaali*, *العربية*, *English*. |
| 3 | Home | Yes | Grid/list of 5 categories + Duas + Settings entry. Shows "Continue where you left off" card if a step was in progress. | |
| 4 | Male/Female Selection | Yes | **Bottom sheet, not a full screen.** Shown when opening Ghusl or Kafan (and Janazah/Burial only if content has gender variants). Choice remembered; switchable via a toggle in the Category Overview app bar. | Avoids a mandatory extra screen for categories where gender doesn't change anything. |
| 5 | Guidance Categories | Yes | **Merged into Home** (categories are the Home content) + a **Category Overview** screen listing the steps of one category. | Avoids a separate "categories" screen duplicating Home. |
| 6 | Step-by-Step Guidance | Yes | **Step Viewer** — one reusable screen for all 5 categories. Swipe/next/previous, progress "3 / 9", illustration, Arabic text, translation, source chip. | |
| 7 | Duas | Yes | List grouped by context (at death, during prayer, at burial, for the family) + Dua Detail. Duas referenced inside steps open the same Dua Detail. | Single source of truth: a dua is stored once and linked from steps. |
| 8 | Settings | Yes | Language, text size slider, theme, content version, "Check for updates" (only if online updates approved), links to References and About. | |
| 9 | References & Sources | Yes | List of all sources (Qur'an, hadith collections, fiqh books) with full citation; filterable; deep-link from a step's source chip scrolls to that source. | |
| 10 | About & Disclaimer | Added | Small static screen: purpose, scholarly reviewers, disclaimer, version, licences (fonts). | Required for store listing and for trust. Could live inside Settings as a section instead. |

**Result:** the 9 requested screens are covered by **7 real screens + 1 bottom sheet + native splash**, with no duplication.

## 4. Category structure

| Category key | Somali (working title — to verify) | Arabic | English | Gender variants expected |
|---|---|---|---|---|
| `preparation` *(optional)* | Diyaarinta | التجهيز | Preparation (at time of death) | Possibly |
| `ghusl` | Maydhida meydka | غسل الميت | Washing (Ghusl) | **Yes** |
| `kafan` | Kafanta | تكفين الميت | Shrouding (Kafan) | **Yes** |
| `janazah` | Salaadda janaasada | صلاة الجنازة | Funeral Prayer | Minor (imam position) |
| `burial` | Aaseynta | دفن الميت | Burial | Minor |
| `duas` | Ducooyinka | الأدعية | Supplications | No (content may differ by gender in pronoun form, e.g. *lahu / lahā*) |

> Category titles above are placeholders for layout planning only and must be confirmed by the content owner. The `preparation` category is a suggestion — **[DECISION]**.

## 5. Step Viewer layout (wireframe)

```
┌──────────────────────────────────┐
│ ←  Washing (Ghusl) · Male   3/9  │  app bar + gender toggle
├──────────────────────────────────┤
│  ███████░░░░░░░░░░░  progress    │
│                                  │
│  [ illustration, optional ]      │
│                                  │
│  Step 3 — <title>                │  in UI language
│  <instruction body>              │  in UI language
│                                  │
│  ┌ Arabic text (RTL, Amiri) ──┐  │  shown when the step has Arabic text
│  └────────────────────────────┘  │
│  ⚠ note / difference of opinion  │  optional
│  📖 Source: Sahih Muslim 939  ›   │  opens References
│  [Draft – not verified]          │  debug builds only
├──────────────────────────────────┤
│   ‹ Previous          Next ›     │
└──────────────────────────────────┘
```

In Arabic UI the whole layout mirrors (RTL); "Next" points left.

## 6. Navigation & state rules
- Back from Step Viewer returns to Category Overview (not Home).
- Last opened `(category, gender, step)` saved locally → "Continue" card on Home.
- Changing language anywhere re-renders immediately without restart.
- Changing gender inside a category keeps the user on the equivalent step number if it exists, otherwise step 1.

## 7. Open questions
1. Is a `preparation` category (closing eyes, covering, informing, haste) wanted?
2. Should About be a separate screen or a section of Settings?
3. Should the app offer a "Quick checklist" mode (single page, tick boxes) in addition to the step viewer? Not included by default to avoid duplication.
