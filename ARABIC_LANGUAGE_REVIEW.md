# Arabic Language Review

Date: 2026-11-30
Reviewer: automated assistant (Claude). **This is not scholarly approval.** Nothing in the app is marked as approved by this review, and `verification.status` in the content was not changed.

This file covers the grammar (naḥw), morphology (ṣarf), case endings (iʿrāb), spelling (imlāʾ), tashkeel and punctuation of the Arabic text. The full before/after text is in `ARABIC_CONTENT_CHANGELOG.md`.

## 1. Overall assessment

The Arabic content was already correct, plain Modern Standard Arabic with consistent fiqh terminology. No grammatical errors were found in the unvocalized text, and no wording was changed. The work consisted of:

- adding full tashkeel (343 unique strings);
- 12 punctuation improvements;
- 3 corrections inside quotations (diacritics and one spelling);
- 2 plural rules made grammatically complete.

## 2. Grammar decisions worth knowing

These are places where the vocalization depends on a grammatical choice. They are listed so that a reviewer can confirm them.

| Text | Vocalization | Reason |
|---|---|---|
| لا قراءة مقررة | لَا قِرَاءَةَ مُقَرَّرَةً | The noun after the generic «لا» is built on fatḥah; its adjective follows in the accusative. |
| لا خطوات | لَا خُطُوَاتِ | A sound feminine plural after the generic «لا» is built on kasrah (fatḥah is also allowed). |
| في خمسة أثواب: إزار وخمار وقميص ولفافتين | …: إِزَارٍ وَخِمَارٍ وَقَمِيصٍ وَلِفَافَتَيْنِ | The list is in apposition (badal) to «أثواب», so it is genitive, which the original «لفافتين» already showed. |
| خمسة أثواب: إزار وقميص وخمار ولفافتان (caption) | …: إِزَارٌ وَقَمِيصٌ… | A free-standing caption, so nominative (the original «لفافتان» already showed this). |
| يغسّل الرجلَ الرجالُ / تغسّل المرأةَ النساءُ | يُغَسِّلُ الرَّجُلَ الرِّجَالُ | Object placed before the subject; the source already marked these two endings. |
| يُدخل المرأةَ قبرَها الرجالُ | يُدْخِلُ (active) | The men are the subject. Elsewhere «يُدْخَلُ الْمَيِّتُ» is passive. |
| من حيث الجملة | مِنْ حَيْثُ الْجُمْلَةُ | «حيث» is followed by a nominal clause, whose subject is nominative. |
| ثم الميت ملفوفًا (caption) | ثُمَّ الْمَيِّتُ مَلْفُوفًا | «ملفوفًا» is a circumstantial (ḥāl), as the original tanwīn showed. |
| غسل الميت | غُسْلُ الْمَيِّتِ | Used for the rite throughout. «غَسْل» (the act of washing) is also correct. «غَسْلَة» (one washing) keeps fatḥah. |
| آل عمران | آلُ عِمْرَانَ | «عمران» is a diptote. |
| ابن ماجه | ابْنُ مَاجَهْ | The common pronunciation, with a sounded hāʾ and sukūn. |
| حديث {number} | حَدِيثٌ {number} | A label followed by a number. «حَدِيثُ رَقْمِ…» would be an alternative wording. |

**Plural forms.** Arabic counted nouns change with the number. 3–10 take a genitive plural («٦ خُطُوَاتٍ»), 11–99 an accusative singular («١١ خُطْوَةً»), and 100+ a genitive singular («١٠٠ خُطْوَةٍ»). The strings had one form covering both 11–99 and 100+. A `many` case was added so that each range is correct.

**Single-word labels** (buttons and badges such as «ابْدَأْ», «رَجُلٌ», «مُسْتَحَبٌّ») were given full endings, as the request asked for every word. If the owner prefers labels without final case endings, which is common in app UIs, only the last mark of each label needs to be removed.

## 3. Punctuation changes (12)

All of them separate clauses; no words changed.

- **Semicolon «؛» before a reason clause** («فَإِنَّ…», «لِأَنَّ…», «فَقَدْ…»), which Arabic usage prefers to a comma. This applies to the death step, the Abū Ḥanīfah opinion, gentleness with the deceased, after-burial duʿāʾ, and food for the family.
- **Comma added** to separate clauses or list items:
  - «أَقَلُّهُ ثَوْبَانِ، وَالسُّنَّةُ ثَلَاثَةٌ» and its five-garment counterpart;
  - the caption of the right-side illustration;
  - the al-Ḥasan al-Baṣrī quote;
  - the ruling on women following the funeral (around «لَا سِيَّمَا»);
  - the sync message.
- **Colon** in «رِوَايَتَانِ، أَصَحُّهُمَا: لَا يُصَلَّى عَلَيْهِ».

## 4. Items for qualified human review

Please have a scholar or a qualified Arabic editor check these items. None of them is a known error. They are places where a choice was made, or where the source edition should be compared.

1. **Muslim 975 (`dua.visiting_graves`)**: confirm «وَلَكُمُ الْعَافِيَةَ» (ḍammah on the mīm) against a printed edition of Ṣaḥīḥ Muslim. The stored text had «وَلَكُمْ».
2. **Muslim 966 (`burial.grave`)**: confirm «عَلَيَّ» against the edition. The stored text had «عَلَىَّ».
3. **Spacing in the closing-the-eyes duʿāʾ (Muslim 920)**: the stored text has « . » before «وَنَوِّرْ» in both the masculine and feminine forms. It was left as is because it may reflect the edition. The plain copy now reads without the stray full stop.
4. **Braces in the hasten-the-funeral hadith (Bukhārī 1315)**: «{إِلَيْهِ}» is in braces, apparently an editorial addition of the edition. It was left unchanged; please confirm whether it should be shown.
5. **Abū Ṭalḥah step (`burial.lowering.female`, Bukhārī 1285)**: «بَعْدَ أَنْ سَأَلَ» does not name who asked. In the hadith the Prophet ﷺ asked. Consider «بَعْدَ أَنْ سَأَلَ النَّبِيُّ ﷺ» so the text is not misread. This is a wording change, so it was not made.
6. **Fiqh school attributions** in the “differences” sections were vocalized only; their accuracy was not re-checked in this pass. The content's own `verification.status` remains `pending_verification`.
7. **Al-Ḥasan's statement** (`janazah.child`): the step quotes it as active «يَقْرَأُ» in `original_text`, and the summary uses passive «يُقْرَأُ». Both are fine in context; listed only for consistency.
8. **Label endings**: decide whether single-word UI labels keep final case endings (see section 2).

## 5. Terminology (checked for consistency)

The following terms are used the same way throughout:

| Concept | Term |
|---|---|
| Washing | غُسْلُ الْمَيِّتِ / تَغْسِيلٌ |
| Shrouding | تَكْفِينٌ / كَفَنٌ / لَفَائِفُ |
| Funeral prayer | صَلَاةُ الْجَنَازَةِ (the funeral) and الْجَنَائِزُ (plural) |
| Burial | الدَّفْنُ / اللَّحْدُ / الشَّقُّ |
| Rulings | فَرْضُ كِفَايَةٍ، وَاجِبٌ، سُنَّةٌ، مُسْتَحَبٌّ، مُبَاحٌ، مَكْرُوهٌ، حَرَامٌ |
| Schools | الْحَنَفِيَّةُ، الْمَالِكِيَّةُ، الشَّافِعِيَّةُ، الْحَنَابِلَةُ، الْجُمْهُورُ |

«الجَنازة» is vocalized with fatḥah. «الجِنازة» is also correct; fatḥah is the common choice for the deceased on the bier. The hadith quotations keep their own «بِالْجِنَازَةِ».
