# Warbixinta Hagaajinta Luqadda Soomaaliga

> 2026-11-27 · Nooca nuxurka `2026.11.27-1` · Kaliya qoraalka Soomaaliga ayaa la beddelay.
> Naqshadda, midabada, xogta, iyo shaqada app-ka **isma beddelin**. Aayadaha, xadiisyada iyo ducooyinka Carabiga **lama taaban**.

## 1. Shaashadaha la eegay
Bilowga (Splash), Hagaha (Home), Dooro ninka/naagta, Dulmarka qaybta, Tallaabada, Ducooyinka, Dejinta (luqadda, midabka shaashadda, cabbirka qoraalka, cusboonaysiinta, siyaasadda arrimaha gaarka ah, ku saabsan), farriimaha khaladka/internet la'aanta, iyo calaamadda dib-u-eegista.

## 2. Qaamuuska ereyada (la mideeyay)
| Fikradda | Ereyga la isticmaalayo | Ha isticmaalin |
|---|---|---|
| Washing the deceased | **Maydhidda meydka** | qubeyska, ghusl (keli ahaan) |
| Shrouding | **Kafanidda meydka** | Kafan-gelinta |
| Funeral prayer | **Salaadda janaasada** | — |
| Burial | **Aasidda meydka** / **aaska** | Aasidda (keli ahaan, cinwaan ahaan) |
| Duas (tab) | **Ducooyinka** | Ducooyin |
| Guide (tab) | **Hagaha** | Hage |
| Settings (tab) | **Dejinta** | Dejin |
| References | **Tixraacyada** | — |
| Takbir | **Takbiirta** (koowaad, labaad…) | — |
| After | **ka dib** (laba erey) | kadib |
| Sin | **dembi** | denbi |
| Al-Fatiha | **Faatixada** | Suuratul-Faatixa |
| Previous / Next | **Kii hore** / **Xiga** | Hore |
| Theme | **Midabka shaashadda** | — |
| System theme | **Taleefanka** | Sida taleefanka (way go'aysay 375 px) |

## 3. Tusaalooyin: ka hor → ka dib
| Meesha | Ka hor | Ka dib |
|---|---|---|
| Badhanka | Hore | Kii hore |
| Qaybta | Kafan-gelinta | Kafanidda meydka |
| burial.after | in Alle sugo (tathbiit) | in Alle ku xasiliyo jawaabta (tathbiit) |
| burial.grave | Qabriga waa la qotomiyaa, waa la ballaariyaa… | Qabriga waxaa loo qodaa si qoto dheer, ballaaran oo wanaagsan. |
| burial.grave_shape | la siman jiray | la simi jiray |
| janazah.takbir1 (Xanafi) | Akhris lama qorin; … nimad ducadeed … (aragtida dhaqanka) | Akhris gaar ah looma sharciyeyn; … niyad duco ama ammaan ah … (riwaayadda caanka ah ee madhabka) |
| ghusl.odd_washes | hal jumlad dheer | laba jumladood oo cad |
| Siyaasadda | …xog shakhsi ah ah… | …xog shakhsi ah… |
| Internet la'aan | (farriin dheer) | Internet lama helin. Nuxurka hadda jira ayaa la isticmaalayaa. |
| Calaamadda dib-u-eegista | (farriin dheer) | Nooca dib-u-eegista: culimadu weli ma ansixin nuxurkan. Ha u qaadan xukun diini ah oo rasmi ah. |

## 4. Faylasha la beddelay
- `lib/l10n/app_so.arb` (+ `app_localizations*.dart` oo dib loo sameeyay)
- `assets/content/steps.json` — 15 tallaabo (qoraalka `so` oo kaliya)
- `assets/content/duas.json` — 3 tarjumood (`so` oo kaliya)
- `assets/content/manifest.json` — nooca `2026.11.27-1`
- `assets/illustrations/illustrations.json`, `tool/illustrations/generate.js` — hal qoraal-hoosaad ("ka dibna")
- Tijaabooyinka: `test/widget_test.dart`, `test/quality_test.dart`, `test/content_sync_test.dart`, `test/content_update_controller_test.dart`, `integration_test/app_flow_test.dart`
- `CHANGELOG.md`, warbixintan

Script ilaalin ah ayaa xaqiijiyay in Carabiga, Ingiriisiga, tixraacyada iyo xaaladaha ansixinta aysan isbeddelin.

## 5. Waxyaabaha u baahan hubinta culimo ku hadla Soomaali
1. **"Kafanidda meydka"** — ma yahay ereyga ugu caansan, mise "kafan-gelinta / kafansashada"?
2. **"Akhris gaar ah looma sharciyeyn"** (Xanafi, takbiirta 1aad) — ma u dhigmaa macnaha asalka ah?
3. **"riwaayadda caanka ah ee madhabka"** — tarjumaadda "ẓāhir al-riwāya".
4. **"in Alle ku xasiliyo jawaabta (tathbiit)"** — burial.after.
5. **dua.child** — tarjumaadda "farat / salaf" (lama beddelin; waa in la hubiyo).
6. Habka **"(scw)"** iyo erayada sharafta — midayn.
7. **"Taleefanka"** (doorashada midabka) — ma cad yahay isticmaalaha?

Nuxurka oo dhan wuxuu weli ku jiraa **pending/draft** — waxba lama ansixin.

## 6. Arrimaha harsan
- Qoraalada Soomaaliga ah ee kale (description-ada aan la taaban) waa in qof Soomaali ku hadla oo culimo ah uu akhriyo.
- Lama tijaabin taleefan dhab ah; web 375 px iyo widget tests ayaa la isticmaalay.

## 7. Xaqiijin
- `flutter analyze`: nadiif · `flutter test`: **112/112** waa gudbeen.
- Naqshadda, midabada, astaamaha, xogta iyo offline-ka isma beddelin.
