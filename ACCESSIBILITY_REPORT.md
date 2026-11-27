# Warbixinta Gaadhsiinta (Accessibility)

> 2026-11-27 · Prompt 12 · Kaliya isbeddello loo baahan yahay gaadhsiinta ayaa la sameeyay.
> Nuxurka diiniga ah (`assets/content/*`), sawirada, tixraacyada, navigation-ka (Prompt 10) iyo qoraalka Soomaaliga (Prompt 9) **isma beddelin**.
> Fiiro gaar ah: Prompt 11 (bandhigga nuxurka) laguma samayn fadhigan. Waxa ilaalinaya waa Prompts 1–10.

## 1. Dhibaatooyinka la helay
| # | Dhibaatada | Halkee | Heerka |
|---|---|---|---|
| 1 | Qoraal weyn (200%): badhamada "Kii hore / Xiga / Dhammee" waxay noqonayeen "Kii h…", "Xi…" | Tallaabada | Sare: talaabada muhiimka ah ayaa qarsoomaysay |
| 2 | Qoraal weyn: magaca shaashadda ee bar-ka sare wuu go'ayay ("Salaadda jan…"); isticmaaluhu ma oga meesha uu joogo | Liiska qaybta, tallaabada | Sare |
| 3 | Qoraal weyn: doorashooyinka midabka ("Taleef…", "Iftii…") way go'ayeen | Dejinta | Dhexe |
| 4 | Xuduudaha badhamada outline-ka, radio-yada aan la dooran iyo segment-yada: **1.72:1** (iftiin) / **2.23:1** (mugdi); WCAG 1.4.11 wuxuu doonayaa 3:1 | Meel kasta | Dhexe |
| 5 | Doorashada midabka la doortay waxaa lagu garanayay midab khafiif ah oo kaliya (1.18:1) | Dejinta | Dhexe |
| 6 | Animation-ka lama joojin karin: splash, kala-gudubka bogagga, tallaabooyinka | Meel kasta | Dhexe |
| 7 | Akhriyaha shaashadda: cinwaannada qaybaha, ducooyinka iyo tallaabooyinka looma calaamadin "heading" | Meel kasta | Dhexe |
| 8 | Akhriyaha shaashadda: Carabiga (aayado/ducooyin) looma calaamadin luqad Carabi ah, sidaas darteed codka Soomaaliga/Ingiriisiga ayaa akhrin lahaa | Ducooyinka, tallaabooyinka | Dhexe |
| 9 | Akhriyaha shaashadda: marka tallaabo la beddelo, wax laguma dhawaaqin | Tallaabada | Hoose |

Wax qoraal ah oo is-dul-saaran (overflow) ama shaashad aan la isticmaali karin lagama helin 200%. Tijaabada ayaa xaqiijisay (eeg §8).

## 2. Waxa la xalliyay
1. **Badhamada tallaabada:** marka qoraalku ka weyn yahay 130%, badhamadu way is-dul fuulaan, mid walba ballac buuxa leh. "Kii hore" ayaa kor ka jira, "Xiga" hoostiisa. Qoraalku wuxuu qaadan karaa 2 sadar.
2. **Bar-ka sare:** cinwaanku wuxuu koraa ilaa 1.5×, kadibna wuu yaraadaa si uu u wada galo. Weligiis lama gooyo.
3. **Doorashada midabka:** qoraal caadi ah → segment, kan la doortayna waa **far adag (bold)**, oo aan midab keliya ahayn. Qoraal weyn (>130%) → liis radio ah oo toos ah, sida Luqadda.
4. **Xuduudaha kontaroolada:** `outline` → `#8A857B` iftiin (**3.67:1** kaarka, 3.46:1 asalka) iyo `#6F7E78` mugdi (**3.91:1**, 4.34:1). Midabada brand-ka (cagaar, ciid) isma beddelin.
5. **Dhaqdhaqaaq yar (reduced motion):** marka nidaamku leeyahay "remove animations" / "Reduce Motion":
   - splash-ku si toos ah ayuu u gudbaa;
   - bogaggu animation la'aan ayay isu beddelaan;
   - tallaabooyinku way boodaan, ma simbiriirixdaan;
   - bar-ka horumarka animation ma laha.
6. **Headings:** cinwaannada qaybaha (SectionHeader), madaxa bogga, cinwaanka tallaabada, cinwaanka ducada iyo cinwaanka Nin/Haweeney waa `header`.
7. **Carabiga:** `ArabicText` wuxuu leeyahay `LocaleStringAttribute(ar)`. TalkBack/VoiceOver waxay isticmaalaan cod Carabi haddii taleefanka uu mid ku rakiban yahay. Qoraalka Carabiga lafihiisa lama taaban.
8. **Horumarka:** "Tallaabo 3 / 9" waa `liveRegion`, waana lagu dhawaaqaa marka tallaabo la beddelo.

## 3. Shaashadaha iyo qaybaha la hagaajiyay
Tallaabada · Liiska qaybta · Ducooyinka · Dejinta · Splash · Xulashada Nin/Haweeney · AppTopBar · AppButton · SectionHeader · PageHeader · ArabicText · StepProgressIndicator · theme-ka (outline, segment, kala-gudubka bogagga).

## 4. Natiijada kala-duwanaanshaha midabada (la xisaabiyay + tijaabo)
| Lammaane | Iftiin | Mugdi | Shuruud |
|---|---|---|---|
| Qoraalka jirka / asal | 15.09 | 15.47 | 4.5 |
| Qoraal khafiif / kaar | 5.63 | 7.42 | 4.5 |
| Tixraac (cagaar) / saf | 7.38 | 8.26 (kaar) | 4.5 |
| Calaamadda badhanka / cagaar | 8.01 | ✓ (tijaabo) | 4.5 |
| Qoraalka dib-u-eegista (amber) | 5.66 | ✓ (tijaabo) | 4.5 |
| Xuduudda kontaroolka / kaar | 1.72 → **3.67** | 2.23 → **3.91** | 3.0 |

Kuwa harsan (qurxin keliya ah, sidaas darteed looma baahna 3:1): xariiqda ciidda ee NoteBox (2.91:1). Qoraalka iyo astaanta ayaa macnaha sida.

## 5. Bartilmaameedyada taabashada
- `androidTapTargetGuideline` (48×48) iyo `iOSTapTargetGuideline` (44×44) waa la tijaabiyay:
  - Soomaali: iftiin iyo mugdi;
  - Carabi: iftiin iyo mugdi;
  - shaashadaha: Hagaha, liiska qaybta, tallaabada, Ducooyinka, Dejinta.
- Badhamada tallaabada: ≥48 px dherer, ballac buuxa, 200% qoraal.
- Ma jiro ficil muhiim ah oo u baahan swipe: Kii hore/Xiga had iyo jeer waa muuqdaan.

## 6. Waayeelka
- Badhamo waaweyn oo ballac buuxa leh marka qoraalku weyn yahay.
- Calaamad kasta waa qoraal: astaan keliya laguma tiirsana.
- Magaca shaashadda had iyo jeer waa muuqdaa.
- Animation la'aan haddii la doorto.
- Cabbirka qoraalka ee app-ka (Dejinta) iyo kan nidaamka way is-dhufanayaan (ilaa 200%).

## 7. Faylasha la beddelay
- `lib/core/theme/app_colors.dart`: `outline` (3:1)
- `lib/core/theme/app_theme.dart`: segment border, `ReducedMotionPageTransitionsBuilder`, `reduceMotion()`
- `lib/presentation/components/app_top_bar.dart`: cinwaan aan go'in; PageHeader heading
- `lib/presentation/components/app_button.dart`: 2 sadar
- `lib/presentation/components/content_widgets.dart`: SectionHeader heading; ArabicText luqad Carabi
- `lib/presentation/components/step_progress_indicator.dart`: liveRegion; reduced motion
- `lib/presentation/screens/step_viewer_screen.dart`: badhamo is-dul-saaran; jumpToPage; heading
- `lib/presentation/screens/settings_screen.dart`: bold selection; liis radio qoraal weyn
- `lib/presentation/screens/splash_screen.dart`, `duas_screen.dart`, `gender_selection_sheet.dart`
- **Cusub:** `test/accessibility_test.dart` (18 tijaabo)

Dependency cusub ma jirto. Xog, schema iyo backend lama taaban.

## 8. Tijaabooyinka la sameeyay iyo natiijooyinka dhabta ah
| Tijaabo | Natiijo |
|---|---|
| `flutter analyze` | **Wax khalad ah ma jiro** |
| `flutter test` (dhammaan) | **140/140 waa gudbeen** (ka hor waxay ahaayeen 122; +18) |
| 200% qoraalka nidaamka × Soomaali/Carabi × 320×568 / 430×932; mid kasta 5-ta qaybood, tallaabo kasta, Ducooyinka, Dejinta, Tixraacyada, Ku saabsan, Asturnaanta, ilaa dhammaadka | ✅ khalad layout ma jiro; ✅ qoraal go'an (…) ma jiro |
| Mugdi + qoraal weyn (1.5 × 1.4) | ✅ |
| Kala-duwanaanshaha midabada (14 lammaane × iftiin/mugdi) | ✅ |
| Flutter guideline tests (tap target, label, text contrast): so-mugdi, ar-iftiin, ar-mugdi | ✅ (so-iftiin horay ayuu u jiray, wuu gudbay) |
| Semantics: headings, Carabi `ar`, liveRegion, sharaxaadda sawirka, logo-ga oo aan laba jeer la akhrin | ✅ |
| Kala-horreynta akhriska tallaabada: horumar → cinwaan → tilmaam → tixraac → Kii hore → Xiga | ✅ |
| Reduced motion: splash toos, bog animation la'aan, tallaabo boodda | ✅ |
| Liiska radio ee midabka (200%) | ✅ |
| RTL Carabi | ✅ (tijaabooyinka 200% + guideline ee Carabiga) |
| Offline | Isbeddel offline ah ma jiro; dhammaan tijaabooyinku waxay isticmaalaan nuxurka app-ka ku jira oo internet la'aan ah |
| Browser (web, 375 px) | Waa la eegay: Dejinta (bold selection, xuduud cad) iyo Hagaha. Cabbirka ugu sarreeya ee slider-ka browser-ka laguma beddeli karin; tijaabooyinka widget-ka ayaa daboolay |

## 9. Tijaabooyinka aan la samayn karin
- **Android TalkBack** (taleefan dhab ah ama emulator): kombuyuutarkan emulator image ma laha, taleefanna kuma xirna.
- **iOS VoiceOver:** macOS / iPhone ma jiro.
- **Codka Carabiga ee TTS:** waxay ku xiran tahay taleefanka. Calaamadda `ar` waa la xaqiijiyay; codka dhabta ahna lama maqlin.
- **Keyboard / switch access** qalab dhab ah.

Kuwan waa in lagu sameeyo taleefan dhab ah ka hor intaan la daabicin. Eeg `RELEASE_CHECKLIST.md`.

## 10. Arrimaha harsan
- Sharaxaadda sawirada (`alt`) waxay ku jiraan nuxurka, waana **pending/draft**. Lama beddelin, wax cusubna lama alifin. Waxay u baahan yihiin hubin culimo, sida sawirada lafahooda.
- Qoraalka "Sawir lama ansixin" waxaa lagu akhriyaa sharaxaadda sawirka. Taasi waa ula kac: isticmaaluhu wuu ogaanayaa in sawirka aan la ansixin.
- Segment-ka midabka ee la doortay wuxuu weli leeyahay buuxin khafiif ah (1.18:1), laakiin far adag ayaa calaamad u ah. Liiska radio-gu wuxuu shaqeeyaa marka qoraalku weyn yahay.
- Xariiqda NoteBox (2.91:1) waa qurxin.
- Luqadda Soomaaliga: TalkBack/VoiceOver cod Soomaali ah badanaa ma laha. App-ku ma xallin karo; waa xadka nidaamka.

## 11. Xaqiijin
- Aayad, xadiis, duco, xukun, tarjumaad, sawir ama tixraac midna **lama beddelin**; `git diff assets/` waa madhan.
- Navigation-ka Prompt 10, qoraalka Soomaaliga ee Prompt 9 iyo naqshadda Prompt 8 waa sidoodii, marka laga reebo:
  - midabka xuduudda kontaroolada, oo la madoobeeyay si loo gaaro 3:1;
  - badhamada tallaabada, oo is-dul fuula marka qoraalku weyn yahay oo kaliya.
- Offline, luqadaha, Nin/Haweeney, cusboonaysiinta nuxurka iyo albaabka ansixinta waa sidoodii.
