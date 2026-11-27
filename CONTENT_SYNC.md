# Content Synchronization — Hagidda Janaasada

> Phase 5 · 2026-11-27 · Implementation: `lib/data/content_sync_service.dart`, `content_store.dart`, `content_loader.dart`, `lib/application/content_update_controller.dart`

## 1. When checks happen

| Trigger | Condition | Effect when an update is found |
|---|---|---|
| Automatic | After the first frame, if **auto updates are on**, a **URL is configured**, and the last check was **more than 24 h ago** | Downloaded and activated on disk; **used from the next launch** (no switch mid-reading) |
| Manual: Settings, "Check now" | URL configured | Downloaded, activated and **applied immediately** |

There are no popups. The outcome appears only in Settings.

## 2. Algorithm

```mermaid
flowchart TD
  A[GET manifest.json] -->|network error / timeout| OFF[offline — nothing changed]
  A -->|HTTP ≠ 200| SE[serverError — nothing changed]
  A --> B{schema supported?<br/>published = true?<br/>version format OK?<br/>min_app_version ≤ app?}
  B -->|no| REJ[rejected — nothing changed]
  B --> C{remote version > active?}
  C -->|no| UTD[upToDate]
  C -->|yes| D[create staging-version/]
  D --> E[for each content file:<br/>reuse identical local copy (sha256)<br/>or download → check size + sha256]
  E --> F[parse + ContentValidator: 0 errors]
  F --> G{every step, dua and<br/>illustration approved?}
  G -->|no| REJ2[rejected + delete staging]
  G --> H[assets: legal path, not duplicate,<br/>skip if identical to bundled,<br/>else download + sha256]
  H --> I{every illustration available<br/>(downloaded or bundled)?}
  I -->|no| REJ2
  I --> J[write manifest.json → rename staging to version/]
  J --> K[atomic swap of active.json<br/>(previous = old version)]
  K --> L[delete packs older than previous]
  E & H -->|network drop| OFF2[offline + delete staging]
```

## 3. Guarantees

| Requirement | How it is met |
|---|---|
| Loads local content immediately | `ContentLoader` reads only disk or bundle; no network before `runApp` |
| Checks for updates when connectivity is available | No connectivity plugin is used; a failed request simply returns `offline` |
| Compares versions | `compareContentVersions` on `YYYY.MM.DD-N` |
| Downloads only what is needed | SHA-256 reuse from the active pack and from bundled assets |
| Validates before activation | Size, SHA-256, JSON parse, `ContentValidator` (IDs, translations, ordering, references, reviewers), schema and app-version checks |
| Validates illustrations | Hash check, legal path (`assets/illustrations/…`, no `..`), and every referenced illustration must exist |
| Atomic apply | The staging folder is renamed into place, then `active.json` is written to a temp file and renamed |
| Preserves the previous version | The pointer keeps `previous`; one previous pack is retained |
| Recovers from interruption | Staging is deleted on error and at every startup; the active pointer is untouched |
| Recovers from damage later | On load, every file's hash is re-checked; on failure, roll back to the previous pack, then to the bundled content |
| Prevents duplicated content | Validator rejects duplicate IDs; asset list rejects duplicate paths; only one pack is active |
| Rejects incompatible or corrupted content | Schema not in `{2}`, `min_app_version` too high, malformed JSON or hash mismatch → `rejected` |
| Only approved and published content | Manifest must have `published: true`, **and** every item must be `approved` with a scholar reviewer (re-checked by the validator in the app) |
| Works when the server is down | `offline` or `serverError`; current content stays in use |

## 4. Status messages (Settings)

| Status | Somali | English |
|---|---|---|
| notConfigured | Cusboonaysiinta online lama habeyn… | Online updates are not set up… |
| upToDate | Nuxurkaagu waa kii ugu dambeeyay. | Your content is up to date. |
| updated (manual) | Nuxur cusub ayaa la soo dejiyay oo la dhaqangeliyay. | New content was downloaded and applied. |
| updated (automatic) | Nuxur cusub waa diyaar; wuxuu shaqayn doonaa marka app-ka dib loo furo. | New content is ready… next time the app opens. |
| offline | Internet lama helin… | No connection… |
| serverError | Adeegga cusboonaysiinta hadda lama heli karo… | The update service is unavailable… |
| rejected | Cusboonaysiinta hubintu way ku guuldareysatay… | The update failed verification… |

Arabic versions are in `lib/l10n/app_ar.arb`.

## 5. Publishing workflow
1. Scholars approve the items in `assets/content/*.json` and `tool/illustrations/generate.js`.
2. Bump `content_version` in `assets/content/manifest.json`.
3. Run `flutter test`. It must pass with 0 validator errors.
4. Run `node tool/publish/build_pack.js`. It refuses unless everything is approved.
5. Upload `dist/content/<version>/`, then `manifest.json` **last**.

Bundled content for the next app release comes from the same JSON files, so the store build and online updates never diverge.
