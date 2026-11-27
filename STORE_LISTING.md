# Store Listing — Hagidda Janaasada

> Draft listing materials. **Do not publish** until the release blockers in `RELEASE_CHECKLIST.md` are resolved and the owner approves.
> Limits were checked against official documentation on 2026-11-27: Google Play name ≤ 30 characters, short description ≤ 80, full description ≤ 4,000.

## 1. App name (≤ 30 characters)
| Language | Name | Length |
|---|---|---|
| All | **Hagidda Janaasada** | 17 |
| Optional subtitle (Apple, ≤ 30) | SO: *Hagaha diyaarinta janaasada* · EN: *Islamic funeral guide* · AR: *دليل تجهيز الجنازة* | ≤ 30 |

## 2. Short description (Google Play, ≤ 80 characters)
- **SO:** Hage tallaabo-tallaabo ah: maydhidda, kafanka, salaadda iyo aaska meydka. (73)
- **EN:** Step-by-step Islamic funeral guide: washing, shrouding, prayer and burial. (75)
- **AR:** دليل خطوة بخطوة لتجهيز الجنازة: الغسل والتكفين والصلاة والدفن. (59)

## 3. Full description

### Somali
Hagidda Janaasada waa hage bilaash ah oo ka caawiya qoysaska iyo mutadawiciinta diyaarinta janaasada muslimka, tallaabo-tallaabo, af-Soomaali, Carabi iyo Ingiriis.

**Waxa ku jira:**
- Marka qofku dhinto: waxa la sameeyo marka ugu horreysa.
- Maydhidda meydka (ghusl), kafan-gelinta, salaadda janaasada iyo aasidda.
- Tilmaamo gaar ah oo nin iyo haweeney ah, meelaha ay ku kala duwan yihiin oo keliya.
- Ducooyinka janaasada iyo aaska, qoraal Carabi ah iyo macnaha.
- Tixraac kasta: Qur'aanka iyo xadiisyada (lambarka iyo darajada), iyo kala duwanaanshaha madaahibta.
- Sawir-jaantusyo fudud oo xushmad leh.
- Wuxuu ku shaqeeyaa internet la'aan. Ma jiro is-diiwaangelin, xayeysiis ama raadraac.

App-kani waa hage guud. Xaaladaha gaarka ah, la tasho sheekh ama imaam aad ku kalsoon tahay.

### English
Hagidda Janaasada is a free guide that helps families and volunteers prepare a Muslim funeral, step by step, in Somali, Arabic and English.

**Inside:**
- At the time of death: what to do first.
- Washing (ghusl), shrouding (kafan), the funeral prayer (salat al-janazah) and burial.
- Separate guidance for a man or a woman, only where the procedures differ.
- Funeral and burial supplications, with the Arabic text and its meaning.
- A reference for every step: Qur'an and hadith with number and grading, plus differences between the schools of fiqh.
- Simple, respectful illustrations.
- Works completely offline. No sign-up, no ads, no tracking.

This app is a general guide. For specific situations, consult a scholar or imam you trust.

### Arabic
تطبيق Hagidda Janaasada دليل مجاني يساعد الأسر والمتطوعين على تجهيز جنازة المسلم خطوة بخطوة، بالصومالية والعربية والإنجليزية.

**المحتوى:**
- عند الاحتضار والوفاة: ما يُفعل أولًا.
- غسل الميت، والتكفين، وصلاة الجنازة، والدفن.
- إرشادات خاصة بالرجل والمرأة فيما يختلفان فيه فقط.
- أدعية الجنازة والدفن بالنص العربي ومعناه.
- مرجع لكل خطوة من القرآن والحديث، مع رقم الحديث ودرجته، وبيان خلاف المذاهب.
- رسوم توضيحية بسيطة ومحترمة.
- يعمل دون اتصال بالإنترنت، بلا تسجيل ولا إعلانات ولا تتبع.

هذا التطبيق دليل عام، وفي الحالات الخاصة استشر عالمًا أو إمامًا تثق به.

> ⚠️ **Accuracy rule:** These descriptions promise *referenced* guidance. They may be used only after the content is scholar-approved. Apple guideline 1.1.5 prohibits "inaccurate or misleading quotations of religious texts".

## 4. Graphics

| Asset | Requirement (verified 2026-11-27) | Status |
|---|---|---|
| Play app icon | 512×512 PNG (32-bit), ≤ 1 MB | ✅ `store/play_icon_512.png` (generated from the app logo) |
| App Store icon | 1024×1024, opaque | ✅ `store/app_store_icon_1024.png` (RGB, no alpha) and in the iOS asset catalog |
| Play feature graphic | 1024×500 JPEG or 24-bit PNG (no alpha) | ❌ To create |
| Play phone screenshots | 2–8, 9:16, ≥ 1080 px recommended | ❌ To capture **after** content approval (a store build currently shows "under review") |
| App Store screenshots | iPhone 6.9" (1320×2868) and/or 6.7"/6.5" class; iPad 13" if iPad is supported | ❌ To capture on macOS/simulator |

**Screenshot plan** (each in Somali, plus Arabic and English sets):
1. Home
2. Male/female choice
3. A washing step with its illustration
4. The funeral prayer position
5. The Duas screen
6. The references screen
7. Settings (language)

## 5. Categories, rating and contact
- **Google Play category:** Books & Reference (alternatively Lifestyle). **App Store:** Reference (secondary: Lifestyle).
- **Content rating:** complete the IARC questionnaire in Play Console (no violence, sexual content, gambling, user interaction or data sharing; it does mention death and burial in an educational way). Complete Apple's updated age-rating questionnaire as well; the expected result is 4+, to be confirmed by the questionnaire.
- **Support:** an email address and a website or privacy-policy URL are **required**. [To be provided by the owner.]
- **Privacy policy URL:** host `PRIVACY_POLICY.md` publicly. [URL to be provided.]

## 6. Data safety (Google Play) and App Privacy (Apple)

| Question | Answer (based on the actual code) |
|---|---|
| Does the app collect or share user data? | **No.** Preferences stay on the device. Optional update requests carry no personal data and are not retained by the developer. *Confirm the hosting provider's log policy first.* |
| Is data encrypted in transit? | Yes. Update downloads are HTTPS only. |
| Can users request deletion? | Not applicable, since nothing is collected. Uninstalling removes local preferences. |
| Apple App Privacy | "Data Not Collected". Data sent only to serve a request and not retained does not need disclosure. |
| Apple tracking (ATT) | No tracking, so no ATT prompt. |

## 7. Release notes (1.0.0)
- **SO:** Nooca ugu horreeya: hage tallaabo-tallaabo ah oo saddex luqadood ah, ducooyin, tixraacyo iyo sawirro; internet la'aan ayuu ku shaqeeyaa.
- **EN:** First release: step-by-step funeral guidance in three languages, with supplications, references and illustrations; works offline.
- **AR:** الإصدار الأول: دليل خطوة بخطوة بثلاث لغات مع الأدعية والمراجع والرسوم، ويعمل دون اتصال.
