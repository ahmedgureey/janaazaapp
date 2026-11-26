# Islamic Sources — Hagidda Janaasada

> Phase 3 · checked 2026-11-26. "Checked" means the reference number, the content and (for hadith) the grade were read on the live source page. **It does not mean a scholar has approved the ruling drawn from it.**

## 1. How the references were checked

| Source type | Edition used | Method |
|---|---|---|
| Qur'an | Quran.com API v4 (`/quran/verses/imlaei`) | The text was fetched by API. The JSON responses are kept in `content_history/phase3_generator/quran_api/`. The app text is compared byte-for-byte against them in a test. |
| Hadith (six books and Bulugh al-Maram) | sunnah.com | Every page was loaded and read. The Arabic was copied from the page with the invisible RTL marks removed. Grades are as shown on the page. |
| Fiqh positions | Bidayat al-Mujtahid (Wikisource), Dar al-Ifta al-Misriyyah, IslamQA, Ibn Baz | Pages were read in full. |
| Fiqh positions | dorar.net/feqhia | **Search extracts only** (the site returned 403). These are marked `checked_online: false`. |

**Grade conventions:**
- Bukhari and Muslim: *sahih* (no grader line on the site).
- Abu Dawud: grade by **al-Albani**, as shown on sunnah.com.
- Tirmidhi, Nasa'i and Ibn Majah: grade by **Darussalam**, as shown. Tirmidhi's own verdict is noted where relevant.

## 2. Qur'an

| Ref | Used in | Link |
|---|---|---|
| 2:156 | `preparation.istirja`, `dua.istirja` | https://quran.com/2/156 |
| 2:155, 2:157, 3:185, 20:55, 80:21, 22:7 | fetched for reference; not yet used in content | https://quran.com |

## 3. Hadith: checked references

**Abbreviations:** B = Bukhari, M = Muslim, AD = Abu Dawud, T = Tirmidhi, N = Nasa'i, IM = Ibn Majah.

| Reference | Topic | Grade | Used in |
|---|---|---|---|
| M 916a | Prompt the dying with *La ilaha illallah* | Sahih | preparation.talqin |
| M 920a | Closing the eyes; dua for Abu Salamah | Sahih | preparation.close_eyes, dua.abu_salamah |
| B 5814, M 942a | Body covered with a hibarah cloth | Sahih | preparation.cover_body |
| M 918a | *Inna lillahi…* and the dua at a loss | Sahih | preparation.istirja, dua.istirja |
| B 1315, M 944a | Hasten with the bier | Sahih | preparation.hasten |
| T 1079, IM 2413 | The believer's soul is suspended by debt | Hasan (DS) | preparation.debts |
| B 1253, M 939a | Washing three, five or more times; sidr; camphor | Sahih | ghusl.ruling, ghusl.odd_washes, ghusl.who_washes.female, kafan.perfume |
| B 1255, B 167 | Begin with the right side and the places of wudu | Sahih | ghusl.start_right_wudu |
| B 1263 | Three braids placed behind her | Sahih | ghusl.female_hair |
| B 1265, M 1206a | Person in ihram: two garments, no perfume, head uncovered | Sahih | ghusl.special_cases, kafan.perfume |
| B 1343 | Martyrs of Uhud not washed | Sahih | ghusl.ruling, ghusl.special_cases, janazah.ruling |
| AD 3141, IM 1464 | Aisha: only his wives would have washed him | Hasan | ghusl.who_washes.male |
| IM 1465 | "I would wash you…" (husband washing wife) | **Da'if (DS)** | ghusl.who_washes.female (differences only) |
| AD 3207, IM 1616 | Breaking a dead person's bone | Sahih (Albani) / Hasan (DS) | ghusl.privacy |
| M 943 | Make the shroud good | Sahih | kafan.minimum |
| B 1276, M 940a | Mus'ab's short shroud: cover the head, idhkhir on the feet | Sahih | kafan.minimum |
| T 994, AD 3878, IM 1472 | White clothes; shroud your dead in them | T: hasan sahih; AD: sahih; IM: hasan | kafan.white |
| B 1264, M 941a | Three white sahuli cloths, no shirt or turban | Sahih | kafan.male |
| AD 3157 | Five pieces for the Prophet's daughter | **Da'if (Albani)** | kafan.female |
| B 1325, M 945a | One or two qirats | Sahih | janazah.ruling, burial.follow |
| AD 3194, T 1034, IM 1494 | Anas: at the man's head and the woman's middle | AD: sahih with a reservation; T, IM: hasan | janazah.position.* |
| B 1332, M 964a | The Prophet stood at the middle of a woman | Sahih | janazah.position.female |
| N 1989 | Fatihah quietly after the 1st takbir; taslim at the end | Sahih (DS) | janazah.takbir1, janazah.takbir4 |
| B 1335 | Ibn Abbas: Fatihah, "so that they know it is Sunnah" | Sahih | janazah.takbir1 |
| B 1245, M 951a | Four takbirs over the Negus | Sahih | janazah.takbir1 |
| B 3370 | The Ibrahimiyyah salah upon the Prophet ﷺ | Sahih | janazah.takbir2 |
| M 963a | 'Awf ibn Malik's funeral dua | Sahih | janazah.takbir3, dua.janazah_awf |
| IM 1498, AD 3201, T 1024 | "Allahumma ighfir li-hayyina…" (wording differs) | IM: hasan; AD, T: sahih | janazah.takbir3, dua.janazah_general |
| B, K. al-Jana'iz bab 65 (mu'allaq) | Al-Hasan al-Basri: Fatihah and a dua over a child | **Athar** (not marfu') | janazah.child, dua.child |
| B 1278, M 938a | Women forbidden to follow funerals, but not strictly | Sahih | burial.follow |
| M 966 | Sa'd: lahd and bricks | Sahih | burial.grave, burial.placing |
| N 2010 | Dig, make deep, make good | Sahih (DS) | burial.grave |
| AD 3215 | Dig and make wide | Sahih (Albani) | burial.grave |
| AD 3208 | The lahd is for us | Sahih (Albani); **T 1045, N 2009, IM 1554 graded da'if** | burial.grave |
| AD 3211 | Enter the grave from the foot end | Sahih | burial.lowering.* |
| B 1285, B 1342 | Abu Talhah went down into the daughter's grave | Sahih | burial.lowering.female |
| AD 3213, T 1046, IM 1550 | *Bismillah wa 'ala sunnati rasulillah* (wording differs) | Sahih | burial.placing, dua.burial_placing |
| IM 1565 | Three handfuls of soil from the head side | Hasan (DS) | burial.soil |
| M 970a, M 969a | No plastering or building; level raised graves | Sahih | burial.grave_shape |
| B 1390b | The Prophet's grave was *musannam* | Sahih | burial.grave_shape |
| Bulugh 578 | Grave raised a hand-span (al-Bayhaqi) | Sahih per Ibn Hibban, as cited | burial.grave_shape |
| AD 3221 | Seek forgiveness and firmness; "he is now being questioned" | Sahih | burial.after |
| AD 3132, T 998, IM 1610 | Food for the family of Ja'far | Hasan | burial.family_food |
| M 975 | Greeting the people of the graves (**no «بكم»**) | Sahih | dua.visiting_graves |
| B 1284, M 923a | Condolence: "To Allah belongs what He took…" | Sahih | dua.condolence |

### 3.1 References that were corrected during checking
- **Nasa'i 1991** is *not* the Abu Umamah narration (it is about 100 people interceding). **1989** is correct.
- **Bukhari 1390** is Aisha's hadith about the graves of prophets. The *musannam* report is **1390b**.
- **"Dig, make wide and deep"** does not appear in any single narration:
  - Abu Dawud: "dig and make wide";
  - Nasa'i: "dig, make deep, make good";
  - Tirmidhi: "dig, make wide, make good".
- **Muslim 975** has no «بِكُمْ».
- **Muslim 963a** ends with «أَوْ مِنْ عَذَابِ النَّارِ» ("**or** from the Fire").
- **Bukhari 1335** reads «لِيَعْلَمُوا» ("so that **they** know").
- **Abu Dawud 3201** puts *iman* with life and *Islam* with death, the reverse of Tirmidhi and Ibn Majah. Tirmidhi 1024 lacks «لاَ تَحْرِمْنَا أَجْرَهُ…».

### 3.2 Found but not used
| Text | Reason |
|---|---|
| AD 3140 / 4015 (Ali: "do not look at the thigh of the living or the dead") | **Da'if jiddan** (Albani) |
| AD 3166, T 1028 (three rows) | Weak as a saying of the Prophet; the practice of Malik ibn Hubayrah is graded hasan. Scholar to decide. |
| "Whoever washes a dead person and conceals… forgiven forty times" | **Not in the six books.** Found in Mustadrak al-Hakim (via Riyad al-Salihin 928); al-Hakim graded it sahih. Not used until a scholar confirms. |

## 4. Fiqh references

| Id | Source | Used for |
|---|---|---|
| bidayat | Ibn Rushd, *Bidayat al-Mujtahid*, Kitab Ahkam al-Mayyit (ar.wikisource.org) | Ghusl ruling, count, wudu, spouses, shroud, martyrs, takbir and Fatihah, taslim |
| daralifta | Dar al-Ifta al-Misriyyah, fatwas 15884, 16290, 21677, 12565, 13809, 12419, 16699, 12664 | Imam position, shroud minimum, raising hands, taslim, women following funerals, screening the grave, facing the qiblah, talqin |
| islamqa | IslamQA answers 155043, 98189, 14012, 72221, 162565, 245030, 105817, 83133 | Cross-checks of the school positions |
| binbaz | Ibn Baz, fatwa 4911 | Contemporary view on talqin |
| dorar | dorar.net/feqhia 1924, 1937, 1968, 1986, 2013, 2017 | **Not read in full (403).** Must be read before approval. |

Dar al-Ifta and IslamQA sometimes argue for a particular position. They are used here only for what they *report* about each school's books.
