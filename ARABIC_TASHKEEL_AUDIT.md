# Arabic Tashkeel Audit

Date: 2026-11-30
Scope: every Arabic string in Hagaha Janazo, both user-facing and bundled for offline use.

The before/after text of every change is in `ARABIC_CONTENT_CHANGELOG.md`. Grammar notes and items left for human review are in `ARABIC_LANGUAGE_REVIEW.md`.

## 1. Sources inspected

Arabic text was collected by a script that walks every string in each file, not by sampling screens.

| Source | Arabic fields | What it holds |
|---|---:|---|
| `assets/content/steps.json` | 293 | 36 step titles and instructions, 22 Qur'an/hadith quotations, book names, scholarly differences (summaries and per-school opinions), 1 internal reviewer note |
| `assets/content/duas.json` | 52 | 8 dua titles, 8 Arabic duas plus 4 feminine forms, their plain-text copies (`translation.ar`), book names, notes |
| `assets/content/sources.json` | 13 | Titles of the 13 reference works |
| `assets/illustrations/illustrations.json` | 44 | 22 image captions and 22 screen-reader descriptions |
| `lib/l10n/app_ar.arb` | 124 | All UI strings: navigation, buttons, settings, dialogs, sync messages, labels |
| `lib/core/l10n/l10n.dart` | 1 | Language name in the language picker |
| `ASSET_MANIFEST.json` | 44 | Copy of the image captions (kept in step with `illustrations.json`) |

Of the 480 Arabic fields in the app files (without the manifest copy), **379 are unique**; book names and common phrases repeat.

Dart source was also searched for hard-coded Arabic. Only the language name was found; everything else comes from the files above.

The local content database is a cache of the same JSON files (`content_store.dart`), so the bundled offline content and anything downloaded later share these strings. The Arabic is therefore available offline without further change.

## 2. Coverage before and after

Coverage = diacritics per Arabic letter. Long-vowel letters (ا و ي) normally carry no mark, so a fully vocalized string scores about 0.6–1.0.

| | Before | After |
|---|---:|---|
| Unique strings fully vocalized | 32 (the quotations) | 377 |
| Unique strings with no tashkeel | 242 | 0 Arabic strings¹ |
| Unique strings partly vocalized | 105 | 0 |

¹ Two strings remain without tashkeel on purpose: the brand name «واتساب», and the Arabic placeholder «فلان / فلانة» inside a Somali note (Somali text was out of scope).

## 3. Items updated

| | Count |
|---|---:|
| Unique strings vocalized | 343 |
| Field values updated (all files, before de-duplication) | 443, plus 44 in `ASSET_MANIFEST.json` |
| Quotations left exactly as published | 30 of 33 unique |
| Quotation lines corrected (diacritics/spelling only) | 6 lines, 3 kinds of fix |
| Strings with a punctuation change | 12 |
| Plural rules extended | 2 (`stepsCount`, `genderDifferencesCount`) |
| UI language name | 1 (`العربية` → `الْعَرَبِيَّةُ`) |

**Letter-for-letter check:** a script removed all diacritics from each new string and compared the letters with the original. All 343 matched. No word was added, removed or respelled in non-quotation text; the only differences are tashkeel and the 12 punctuation changes.

## 4. Vocalization rules applied

- **Full iʿrāb on every word**, including case endings on the last word of titles. Headings and labels are read as the predicate of an implied subject, so they take nominative endings: «الدَّلِيلُ مِنَ الْحَدِيثِ», «الْمَرَاجِعُ وَالْمَصَادِرُ».
- **Definite article:** sukūn on the lām before moon letters («الْمَيِّتُ»). Before sun letters the lām is unmarked and the next letter takes shaddah («الشَّهَادَةَ»).
- **Hamzat al-waṣl** is left unmarked. After the article, the lām takes kasrah to avoid two sukūns meeting: «الِاحْتِضَارِ», «الِاسْتِرْجَاعُ», «الِاتِّصَالُ».
- **Two sukūns meeting** at a word boundary are resolved with a kasrah («اخْتَلَفَتِ الْمَذَاهِبُ», «انْظُرِ الْأَدْعِيَةَ»), or with a ḍammah after mīm al-jamʿ.
- **Tanwīn al-fatḥ** is written on the letter before the alif («خَيْرًا», «رَجُلًا»). The older form «رجلاً» was normalized.
- **Diptotes** (mamnūʿ min al-ṣarf) get a fatḥah in the genitive: «لَفَائِفَ», «أَبُو حَنِيفَةَ», «فُلَانَةَ».
- **Passive verbs** are vocalized as passive where the meaning requires it: «يُغَسَّلُ», «يُصَلَّى عَلَيْهِ», «تُسْتَرُ».
- **Active and passive told apart by context**: «يُدْخَلُ الْمَيِّتُ الْقَبْرَ» (passive), but «يُدْخِلُ الْمَرْأَةَ قَبْرَهَا الرِّجَالُ» (active, with the men as subject).
- **Brand and app names** (Hagaha Janazo, واتساب), numbers, placeholders (`{count}`) and URLs were left as they are.

## 5. Quotations (Qur'an, hadith, duas)

The 33 unique quotations were already fully vocalized from the published hadith editions (sunnah.com) and the Mushaf. They were reviewed word by word and **kept as published**, except for these corrections:

1. **Prophet's honorific** «صلى الله عليه وسلم»: the edition inserts it unvocalized inside 4 hadith and 1 dua. It is now vocalized as «صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ», with no letter changed.
2. **«عَلَىَّ» → «عَلَيَّ»** (Muslim 966): the shaddah sat on an alif maqṣūrah; the word for “upon me” is written with yāʾ and shaddah.
3. **«وَلَكُمْ الْعَافِيَةَ» → «وَلَكُمُ الْعَافِيَةَ»** (Muslim 975): mīm al-jamʿ takes ḍammah before a hamzat al-waṣl. Flagged for human review.

**Qur'an:** Al-Baqarah 2:156 (step `preparation.istirja`) and Āl ʿImrān 3:185 (Home banner) were compared with the standard Mushaf text in simplified (imlāʾī) spelling. Both match letter for letter and vowel for vowel. The app uses imlāʾī spelling, not ʿUthmānī script; this was not changed.

**Plain copies of the duas** (`translation.ar`, `translation_female.ar`) were unvocalized copies of the Arabic duas. They are now vocalized to match the dua text exactly, using the modern spelling «لَا» instead of the edition's «لاَ».

**Limits of this pass:** no quotation was re-fetched online in this pass. The comparison used the text already stored in the app, its recorded sources, and standard Arabic grammar. Section 4 of `ARABIC_LANGUAGE_REVIEW.md` lists what a qualified reviewer should check against printed editions.

## 6. Typography and layout

**Font.** The app bundles no Arabic font. Arabic falls back to the system font: `Noto Naskh Arabic`, then `Geeza Pro`, then `Arial`. On Android this is Noto (full diacritic support), and the web build loads Noto automatically. Screenshots showed correct placement of shaddah with fatḥah or kasrah, of tanwīn and of sukūn, and correct letter joining. Bundling Amiri or Noto Naskh was therefore not needed. It stays an option if a device shows problems, and would require adding the font file to the project.

**Line height (changed).** In Arabic mode the UI used Latin line heights (1.2–1.45), which are too tight for fully vocalized text. `AppTypography.textTheme(arabic: true)` now applies:
- at least 1.7 line height for titles and labels;
- 1.8–1.9 for body text;
- the Arabic font fallback on every text style;
- letter spacing 0 (tracking breaks Arabic joining).

Religious text keeps its own 2.0 line height. Colours, sizes and layout are unchanged. Somali and English are unaffected.

## 7. Search

The app has **no search feature** (searched `lib/`), so there is no search normalization to update. If search is added later, normalize both the query and the content by removing U+064B–U+0652, U+0670 and tatweel (U+0640), so that users can search with or without diacritics.

## 8. Test results (actual)

| Check | Result |
|---|---|
| `flutter analyze` | No issues found |
| `flutter test` (144 tests, including accessibility tests that render Arabic at 200% text size at 320×568 and 430×932 and fail on any cut label) | All 144 passed |
| `flutter build web --release` | Built |
| Browser, Arabic, 477 px wide: Home, stage list, step with hadith | RTL correct, no clipped or overlapping marks, letters joined |
| Browser, Arabic, 320 px wide: step with long text and hadith | Wraps cleanly, no overflow |
| Letter-for-letter script check of all 343 vocalized strings | 343 / 343 identical letters |
| Remaining Arabic without tashkeel (script) | 0 Arabic strings, apart from the brand name and the Somali note |

**Not covered:** the Android APK was not rebuilt and checked on a device in this pass. Dark mode was not checked visually; the accessibility tests cover its contrast.
