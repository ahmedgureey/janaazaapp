# Changelog — Hagaha Janazo

All notable changes. Versions follow `pubspec.yaml` (app) and `assets/content/manifest.json` (content).

## [1.0.0+1] — unreleased (release candidate, NOT approved for publishing)

### Scholarly-differences panel removed (2026-12-24)
- The "Kala duwanaanshaha culimada" panel no longer appears on any step (owner request). The data stays in `assets/content/steps.json`; references are unchanged.

### Wording and default text size (2026-11-28)
- **Text size** starts at 120% on first launch (Settings slider still adjustable; existing users keep their choice).
- **Tab:** "Ducooyin" (was "Ducooyinka").
- **Somali wording (owner request):** "Farad kifaaya" (was "Fard kifaayo"), "duuduub-" (was "duudduub-"), "salliga Nebiga" (was "salli / salaadda / salawaadka Nebiga"), "salliga Ibraahiimiyada", "afaraad" (was "afraad"); in steps, the classification label and illustration captions. Arabic and English unchanged. Content version `2026.11.28-4`.
- Tests: 144 passing.

### Contact card redesign; tighter Home (2026-11-28)
- **Settings → "Xiriirka":** the message text and buttons replaced by the owner's design: a WhatsApp row (0612341376 → wa.me/252612341376) and an Email row (ahmedgureey2018@gmail.com → mailto), each with a tinted icon tile, small label and bold value; tapping a row opens the app.
- **Home:** smaller ayah (Arabic 20 pt, meaning in small text), stage detail and step count on one line, smaller timeline nodes; no overscroll bounce. Fits one phone screen at normal text size.
- Tests: 143 passing.

### Contact card, one-screen Home, compact dua references (2026-11-28)
- **Settings → "Nala soo xiriir":** message asking users to report content that needs correcting, the number 0612341376, and WhatsApp (wa.me/252612341376) and Call buttons. Opened through a small native channel (MainActivity.kt, AppDelegate.swift, window.open on web); no new dependency. iOS part not built or tested here.
- **Home:** "Macluumaad / Tixraacyada" removed (the References screen is gone; each step and dua still lists its references); tighter ayah and stage rows so Home fits one phone screen.
- **Duas:** references in small, secondary text.
- Tests: 143 passing.

### Volumes removed; talqin wording (2026-11-28)
- Volume (mujallad) numbers and the edition lines are removed from all references at the owner's request; references read "Book · Chapter · Hadith N".
- Talqin step: "Marka qofku geeriyoonayo" (when the person is dying) instead of "geeriyoodo".
- Content version `2026.11.28-3`. Tests: 143 passing.

### Name "Hagaha Janazo" and compact Home header (2026-11-28)
- App name is now **Hagaha Janazo** everywhere (launcher on Android and iOS, web, in-app, store text).
- Home: logo, app name and greeting in one compact row; smaller ayah banner with a short reference ("Aal-Cimraan: 185"); all five stages fit on a 375 px phone without scrolling.

### Volumes and shorter evidence label (2026-11-28)
- 89 hadith references show the volume (mujallad) in a named standard edition, e.g. "Saxiix Muslim · Mujallad 2 · Kitaabka Janaa'izta · Xadiis 916a". The edition is shown on the References screen: Bukhari (Dar Tawq al-Najah, 9 vols), Muslim and Ibn Majah (ed. 'Abd al-Baqi), Abu Dawud (ed. 'Abd al-Hamid), Tirmidhi (ed. Shakir), Nasa'i (ed. Abu Ghuddah) — the editions whose numbering matches the hadith numbers used. Volumes follow each chapter's place in those editions; to be confirmed by a scholar.
- The step's Arabic heading is now just "Daliilka xadiiska" / "Daliilka aayadda" / "Daliilka (qowl salaf)".
- Content version `2026.11.28-2`. Tests: 143 passing.

### Toggle, evidence labels, Home ayah, reference chapters (2026-11-28)
- **No man/woman popup:** the stage list has an always-visible "Meydku nin miyaa mise dumar?" with a Rag | Dumar toggle (shared with Duas; default man). The bottom sheet and "Beddel" button are removed, so the phone's navigation bar can no longer hide the choice.
- **Evidence labels:** a step's Arabic text is headed "Daliilka aayadda · Suuradda Al-Baqara · Aayadda 156", "Daliilka xadiiska · Saxiix Muslim 916a" or "Daliilka (qowl salaf)" instead of "Qoraalka asalka ah".
- **References:** 92 hadith/Qur'an references now name the chapter, e.g. "Saxiix al-Bukhaari · Kitaabka Janaa'izta · Xadiis 1253" (chapters checked on sunnah.com page titles; fatwa and fiqh sources unchanged). Volume numbers are not added: they depend on the printed edition.
- **Home:** Qur'an 3:185 ("كُلُّ نَفْسٍ ذَائِقَةُ الْمَوْتِ") with meaning and reference; section title "Dooro qaybta aad u baahan tahay".
- **Duas:** the Arabic text sits in a soft tinted panel.
- Content version `2026.11.28-1`. Tests: 143 passing.

### New logo (2026-11-27)
- App icon and in-app logo replaced with the owner's new logo (funeral prayer scene under an arch, crescent, green). Full-bleed icons fill their corners from the logo's own background so its gradient has no seams.

### Men/women differences shown side by side (2026-11-27)
- A gender-specific step also shows the other version underneath ("Haddii ay haweeney tahay" / "Haddii uu nin yahay"), e.g. who washes a man and who washes a woman; 3 vs 5 shroud cloths; where the imam stands; lowering into the grave.
- Each stage list with differences has a "Farqiga ragga iyo dumarka" card listing them side by side (Nin / Haweeney), including women-only steps such as braiding the hair.
- About sheet: "Internet iyo internet la'aan wuu ku shaqeeyaa." (was "Xog lagama ururiyo…").
- Built from the existing steps; no content changed. Tests: 141 passing.

### Name, icon and men/women duas (2026-11-27)
- **App name:** Hagaha Janaasada (Android label, iOS, web, in-app). Previously "Hagidda Janaasada".
- **Icon:** the owner's logo (white mosque, gold crescent, green) for the launcher (Android, iOS), web, store icons and the in-app logo; generated by `tool/icons/generate_icons_test.dart` from `tool/icons/app_icon_source.webp`.
- **Duas:** a Rag / Dumar choice at the top of the Duas page (shared with the guide's man/woman choice). Four duas carry an optional female wording (`arabic_text_female`, `translation_female`): the two funeral-prayer duas and the child dua (masculine pronoun suffix swapped for the feminine), and the closing-the-eyes dua, where "Abu Salamah" is replaced by (fulan) / (fulana) at the owner's request (its note keeps the original hadith reference). All remain pending scholar review.
- **Removed:** the Content updates section in Settings; the phrase "hana ku celcelin si uu u dhibsado" from the talqin step (same clause in Arabic and English). Content version `2026.11.27-2`.
- **Tests:** 138 passing.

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
- `2026.11.27-2`: female wording for 4 duas, (fulan) in the closing-the-eyes dua, talqin phrase removed. 0 approved.
- `2026.11.27-1`: Somali wording only (15 steps, 3 duas). Statuses unchanged: **0 items approved**.
- `2026.11.26-1`: first content pack. **0 items approved** (29 steps pending, 7 draft; 7 duas pending, 1 draft).
