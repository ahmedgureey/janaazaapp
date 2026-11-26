# Scholar Review Checklist — Hagidda Janaasada

> For the reviewing scholar(s) and translators. Content version `2026.11.26-1`.
> **Nothing in this app is approved yet.** The content was researched with AI assistance and checked against online editions (sunnah.com, Quran.com). It still needs your judgement.
> To see every item with its sources: run a reviewer build (`flutter run --dart-define=SHOW_DRAFT_CONTENT=true`) or read `assets/content/steps.json` and `duas.json`.

## A. Per-item checklist (repeat for every step and dua)

- [ ] The instruction is correct and complete, and nothing that changes the meaning was omitted.
- [ ] The **classification** is correct (fard kifayah / wajib / sunnah / mustahabb / mubah / makruh / haram).
- [ ] Each cited reference actually supports the instruction, not merely a related topic.
- [ ] The hadith grade is acceptable for the way the item uses it.
- [ ] The Arabic original text matches the source, including diacritics.
- [ ] The **differences of opinion** are fair and complete, and no disputed point is presented as agreed.
- [ ] The **Somali** text is natural, correct and faithful (native-speaker reviewer).
- [ ] The **English** text is faithful and not misleading.
- [ ] The **Arabic** title and description are correct.
- [ ] The male/female separation is correct for this item.
- [ ] Decision: **approve / needs revision / reject**. Record your name, role ("scholar") and date in `verification.reviewers`.

## B. Decisions needed from the scholar (policy)

1. **Madhhab presentation.** The app currently shows the majority view in the main text and lists each school's view under "Differences". Should the main text instead follow one school (e.g. Shafi'i, common in Somalia) and list the others as differences? *The app has not silently chosen a school.*
2. **Weak narrations.** Should items supported only by a weak narration plus the scholars' practice (e.g. five pieces for a woman's shroud, AD 3157) be shown, and how should they be labelled?
3. **Feminine pronouns in duas.** The hadith wording is masculine (لَهُ، ارْحَمْهُ). May the app show a feminine version (لَهَا، ارْحَمْهَا) for a woman, or only a note?
4. **Names in the Abu Salamah dua.** May the user replace "Abu Salamah" with the deceased's name?
5. **Which dua wording** to show as primary when narrations differ (Ibn Majah 1498 vs. Abu Dawud 3201 vs. Tirmidhi 1024; AD 3213 vs. T 1046 for the burial words).
6. **Athar.** Is al-Hasan al-Basri's dua for a child (a mu'allaq report in Bukhari) acceptable to show, and with what label?
7. **The "forty times" hadith** (al-Hakim) on concealing the faults of the deceased: include it or not?

## C. Open questions by topic

### At the time of death
- [ ] Confirm "mustahabb" for talqin of the dying, and the advice not to press them (`preparation.talqin`).
- [ ] Is covering the body a general sunnah, derived from B 5814 / M 942 (`preparation.cover_body`)?
- [ ] Is hastening the whole preparation, not only carrying the bier, the right reading of B 1315 (`preparation.hasten`)?
- [ ] Debts are paid before inheritance: add Qur'an 4:11–12 as the reference (`preparation.debts`).

### Washing (ghusl)
- [ ] Ghusl ruling: present the Maliki "sunnah kifayah" view as shown (`ghusl.ruling`)?
- [ ] **Covering the awrah:** supply a reliable reference (AD 3140 is very weak) (`ghusl.privacy`).
- [ ] Wudu for the deceased: reports conflict on the Hanafi position (al-Kasani: sunnah, vs. Ibn Rushd: "not given wudu").
- [ ] Children: at what age may either men or women wash a child? The age of seven is verified only for the Hanbalis. Hanafi and Maliki limits are **unverified**.
- [ ] Tayammum when water is unavailable or would harm the body: **missing step**.
- [ ] Damaged, burned or decomposed bodies; miscarried and stillborn infants: **missing steps**.
- [ ] Definition of a martyr, and which martyrs (e.g. drowning, plague) are washed.

### Shrouding (kafan)
- [ ] Hanafi details of the three pieces for a man (izar, qamis, lifafah?), which were **not verified**.
- [ ] The five pieces for a woman rest on AD 3157, which is **da'if**. Approve the wording "most scholars recommend…"?
- [ ] The minimum shroud: whole body vs. awrah only (minority view among Shafi'is and Malikis).

### Funeral prayer (janazah)
- [ ] Source for the salah upon the Prophet ﷺ **after the 2nd takbir** (`janazah.takbir2`).
- [ ] Source for the dua **after the 3rd takbir**, and whether it is a rukn (`janazah.takbir3`).
- [ ] Maliki position on al-Fatihah: "not the practice of Madinah" is shown. The claim that it is **makruh** was **not verified** and is omitted.
- [ ] Rows (AD 3166 is weak as a saying of the Prophet; the practice is graded hasan): add a step or not?
- [ ] Prayer in absentia and praying at the grave: **missing**.
- [ ] Prayer over a martyr (Hanafi yes; Maliki and Shafi'i no; Hanbali sounder report no): presentation OK?

### Burial
- [ ] Who should lower a woman (mahram, husband, or one who "did not have relations last night"): needs a source.
- [ ] Facing the qiblah: obligatory (Shafi'i, Hanbali) vs. recommended (Maliki); conflicting Hanafi texts.
- [ ] Classification of building over or plastering graves: "haram" per the prohibition wording, or "makruh" per some schools?
- [ ] **Talqin after burial:** disputed. The Hanafi position was **not verified**. Show the difference, or omit the topic?
- [ ] Burial at night, at prohibited times, at sea, or after transport abroad: **missing**.

### Translations
- [ ] Somali religious terms: *fard kifaayo, waajib, sunno, mustaxab, bannaan, makruuh, xaaraan, lalax (lahd), shaqq, kafan, takbiir, qiiraad*. Are these the terms Somali readers expect?
- [ ] Dua meaning translations (Somali and English) are the app team's own and need review.
