# Warbixinta Hagaajinta Socodka iyo Navigation-ka

> **Cusbooneysiin (2026-11-27):** codsiga milkiilaha, "Ducooyinka la xiriira" waa la saaray, tixraacyadana lama taaban karo (kitaabka iyo lambarka oo kaliya). Qaybaha kale ee warbixintan way sidoodii yihiin.

> 2026-11-27 · Prompt 10 · Kaliya navigation-ka iyo socodka isticmaalaha ayaa la beddelay.
> Nuxurka diiniga ah, aayadaha, xadiisyada, ducooyinka, tixraacyada, sawirada, naqshadda (Prompt 8) iyo qoraalka Soomaaliga (Prompt 9) **isma beddelin**.

## 1. Qaabkii hore
```
Splash → [Hagaha | Ducooyinka | Dejinta]
Hagaha → Qaybta (→ Nin/Haweeney haddii loo baahdo) → Liiska tallaabooyinka → Bilow → Tallaabo 1…n → Dhammee → (liiska) → Back → Hagaha
          Tallaabo → Tixraac → Tixraacyada (la iftiimiyay)
Ducooyinka → dhammaan ducooyinka (kooxo)
Dejinta → … → Macluumaad → Tixraacyada | Ku saabsan | Asturnaanta
```

## 2. Dhibaatooyinkii la helay
| # | Dhibaatada | Saameynta |
|---|---|---|
| 1 | Dhammaadka qayb kasta, isticmaaluhu wuxuu ku noqonayay liiskii uu hadda akhriyay, kadib Back → Hagaha → qaybta xigta → Bilow | 4 taabasho si loo gaaro qaybta xigta; qofka murugaysan wuu lumi karaa |
| 2 | Tallaabada "Takbiirta 3aad: u duceey meydka" ma lahayn xiriir ducada; ducadu waxay ku jirtay tab kale | Waa in laga baxo tallaabada, la tago Ducooyinka, la raadiyo qaybta saxda ah |
| 3 | Tixraacyada (nuxur diini ah) waxay ku qarsoonaayeen Dejinta | Meel aan la filayn; adag in la helo |
| 4 | Badhanka Back ee taleefanka (Android) tab-ka Ducooyinka/Dejinta wuxuu xiri jiray app-ka | Si lama filaan ah ayuu app-ku u xirmayay |
| 5 | "Dhammee" waxay ka go'aysay 375 px ("Dhamm…") | Badhan aan cadayn |

Wax shaashad ah oo nuxur isku mid ah leh lama helin. Ducooyinka iyo tallaabooyinka qaarkood waxay leeyihiin qoraal Carabi ah oo isku mid ah (tusaale: Istirjaac). Halkii waxaa lagu hayaa macnaha gaarka ah ee goobta (context-specific), sida loo baahnaa, lamana tirtirin.

## 3. Qaabka cusub
```
Splash → [Hagaha | Ducooyinka | Dejinta]
Hagaha → Qaybaha (5, isku xigxiga) + Macluumaad → Tixraacyada
  Qaybta → Liiska tallaabooyinka + "Ducooyinka la xiriira" → Bilow
    Tallaabo → … "Ducooyinka la xiriira" (→ ducada, Back → isla tallaabadii)
    Tallaabada u dambeysa → "Qaybta xigta" (→ tallaabada 1aad ee qaybta xigta)
                           → Dhammee (→ Hagaha)
Back had iyo jeer: Tallaabo → Liiska qaybta → Hagaha
Back tab-ka Ducooyinka/Dejinta → Hagaha (mar labaad → app-ka wuu xirmaa)
```

## 4. Tirada taabashooyinka: ka hor → ka dib
| Socodka | Ka hor | Ka dib |
|---|---|---|
| Qayb dhammaatay → tallaabada 1aad ee qaybta xigta | 4 | **1** |
| Qayb dhammaatay → Hagaha | 2 | **1** |
| Takbiirta 3aad → ducada janaasada (iyo ku noqoshada tallaabada) | 3 + raadin, meeshii waa lumaysay | **1**, Back → isla tallaabadii |
| Hagaha → liiska Tixraacyada | 2 + scroll (Dejinta) | **1** (Hagaha) |
| Hagaha → tallaabada 1aad ee qayb | 2 (+1 Nin/Haweeney) | 2 (+1), isma beddelin |

## 5. Shaashadaha la isku daray / la saaray
- **Shaashad lama tirtirin.** Ma jirto shaashad nuxur isku mid ah oo ah.
- Galitaanka **Tixraacyada** ee Dejinta waa la saaray, waxaana loo wareejiyay Hagaha. Sababta: tixraacyadu waa qayb ka mid ah hagidda diiniga ah, ma aha dejin; hadda hal meel ayay ku jiraan. Shaashadda Tixraacyada lafteedu isma beddelin, wali waa laga gaaraa tallaabo kasta.
- **Ducooyinka la xiriira** ma koobiyeeyaan ducada. Waxay furaan kaarka ducada ee asalka ah (DuasScreen), sidaas darteed qoraalku hal meel ayuu ku jiraa.

## 6. Sida loo helo ducooyinka la xiriira
Xiriirka waxaa laga soo saaraa **tixraac la wadaago** (isla kitaab + isla lambar xadiis). Xog cusub lama abuurin, schema-dana lama beddelin. Tusaalooyin:
- `janazah.takbir3` → Muslim 963 → Ducada salaadda janaasada (1) iyo (2)
- `preparation.istirja` → Ducada musiibada
- `preparation.close_eyes` → Ducada marka indhaha la isku qabto
- `janazah.child` → Ducada ilmaha yar
- `burial.placing` → Marka meydka qabriga la dhigayo

Nooca dukaanka (0 ansixin) wax xiriir ah ma muujiyo, waayo ducooyinku waa qarsoon yihiin.

## 7. Routes / faylasha la beddelay
- **Cusub:** `lib/presentation/navigation.dart` (`openCategory`, `nextStage`, `backToHome`), hal meel oo navigation-ka socodka ah
- `lib/data/content_repository.dart`: `relatedDuas`, `relatedDuasForCategory`
- `lib/presentation/screens/home_screen.dart`: Tixraacyada; `openCategory` waxaa loo wareejiyay `navigation.dart`
- `lib/presentation/screens/category_overview_screen.dart`: Ducooyinka la xiriira
- `lib/presentation/screens/step_viewer_screen.dart`: Ducooyinka la xiriira, Qaybta xigta, Dhammee → Hagaha, astaanta badhanka
- `lib/presentation/screens/duas_screen.dart`: `DuasScreen.open` (qayb ka mid ah ducooyinka, oo leh badhan Back)
- `lib/presentation/screens/settings_screen.dart`: Tixraacyada waa laga saaray
- `lib/presentation/screens/root_shell.dart`: `PopScope` (Back → Hagaha)
- `lib/presentation/components/selection_cards.dart`: `LinkRow` (astaan + qoraal + falaar)
- `lib/l10n/app_{so,ar,en}.arb` (+ faylasha la sameeyay): `relatedDuas`, `nextStage`, `referencesSubtitle`
- `test/navigation_test.dart` (cusub), `test/widget_test.dart`
- `CHANGELOG.md`, `SCREEN_FLOW.md`, warbixintan

Route hore lama tirtirin. `ReferencesScreen` wali waa laga gaaraa Hagaha iyo tallaabo kasta, sidaas darteed shaashad gaari la'aan ah ma jirto.

## 8. Tijaabooyinka
- `flutter analyze`: **wax khalad ah ma jiro**
- `flutter test`: **122/122 waa gudbeen** (10 tijaabo navigation oo cusub):
  - kala horreynta qaybaha
  - in ducooyinka la xiriira ay ka yimaadaan tixraac la wadaago oo kaliya
  - liiska qaybta → ducada → Back
  - tallaabada → ducada → Back (isla tallaabadii)
  - Qaybta xigta → tallaabada 1aad → Back → liiska → Back → Hagaha
  - Qaybta xigta marka Nin/Haweeney aan la dooran
  - Aasiddu ma laha qayb xigta
  - Tixraacyada ka furma Hagaha, lagana saaray Dejinta
  - Back-ga taleefanka tab-ka Ducooyinka → Hagaha
  - nooca dukaanka: qayb kasta waxay furtaa bog "la hubinayaa"
- **Browser (web, 375 px):** Hagaha → Salaadda janaasada → ducada → Back → Bilow → tallaabada 7aad → Qaybta xigta → Aasidda (tallaabo 1/8) → Back → liiska → Back → Hagaha. Dhammaan waa la arkay.
- **Offline:** navigation-ku wuxuu isticmaalaa nuxurka app-ka ku jira oo kaliya; wax internet ah uma baahna.

## 9. Arrimaha harsan
- Lama tijaabin taleefan dhab ah (Android/iOS). Back-ga Android waxaa lagu tijaabiyay widget test.
- Ducooyinka `visiting_graves` iyo `condolence` tallaabo la xiriirta ma laha (tixraac la wadaago ma jiro); waxay ku jiraan tab-ka Ducooyinka oo kaliya.
- Bandhigga iyo akhriska nuxurka waxaa loo daayay Prompt 11.

## 10. Xaqiijin
- Nuxur diini ah oo gaar ah **lama tirtirin**; aayad, xadiis, duco, xukun ama tixraac midna **lama beddelin** (`assets/content/*` isma beddelin).
- Sawirada iyo naqshadda (midab, far, astaamo) waa sidoodii.
- Offline, luqadaha, Nin/Haweeney, cusboonaysiinta nuxurka iyo albaabka ansixinta waa sidoodii.
