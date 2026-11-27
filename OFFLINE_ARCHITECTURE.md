# Offline Architecture — Hagidda Janaasada

> Phase 5 · 2026-11-27

## 1. Audit (before Phase 5)

| Area | Finding |
|---|---|
| Local storage | Bundled JSON (`assets/content/*.json`, `assets/illustrations/illustrations.json`) plus `shared_preferences` for settings |
| Backend / network | **None.** No HTTP code, no Supabase or Firebase, and no `INTERNET` permission in the release Android manifest |
| Content loading | `ContentRepository.loadBundled()` at startup; about 120 KB of JSON and 22 SVG files (32 KB) |
| Unnecessary network dependencies | None found |

**The app was already fully offline.** Phase 5 keeps that architecture and adds an *optional* update layer on top. Nothing essential depends on it.

## 2. Principles
1. **Bundled content is the floor.** Every category, both genders, all three languages, all references and all illustrations ship inside the app. They work on first launch in airplane mode.
2. **Local first, always.** Startup reads only local files. There is no network call before or during the first frame.
3. **Updates are optional and invisible.** No connectivity banners, popups or loading screens. Results appear only in Settings.
4. **Never worse than before.** A downloaded pack is activated only after full verification. If it is ever damaged, the app rolls back automatically to the previous pack or to the bundled content.

## 3. Components

```mermaid
flowchart TB
  subgraph App["Flutter app"]
    UI[Screens] --> AS[AppSettings / AppScope]
    AS --> REPO[ContentRepository<br/>in-memory, read-only]
    AS --> CTRL[ContentUpdateController<br/>Settings only]
    LOADER[ContentLoader<br/>startup, no network] --> REPO
    LOADER --> STORE
    LOADER --> BUNDLE[(Bundled assets<br/>JSON + SVG)]
    CTRL --> SYNC[ContentSyncService]
    SYNC --> STORE[(ContentStore<br/>app-support folder)]
    PREFS[(SharedPreferences<br/>settings + update status)]
    AS --> PREFS
    CTRL --> PREFS
  end
  SYNC -- "HTTPS GET only<br/>(optional)" --> HOST[(Static host<br/>manifest.json + packs)]
```

| Component | File | Responsibility |
|---|---|---|
| `ContentRepository` | `lib/data/content_repository.dart` | Parsed content plus the approval gate (store builds show only `approved`) |
| `ContentLoader` | `lib/data/content_loader.dart` | Picks the active pack if valid; otherwise rolls back; otherwise uses the bundled pack |
| `ContentStore` | `lib/data/content_store.dart` | Versioned pack folders, an atomic `active.json` pointer, rollback and clean-up |
| `ContentSyncService` | `lib/data/content_sync_service.dart` | Downloads, verifies, stages and activates |
| `ContentUpdateController` | `lib/application/content_update_controller.dart` | Automatic or manual checks and the status shown in Settings |
| `ContentUpdatesCard` | `lib/presentation/components/content_updates_card.dart` | The Settings UI |

## 4. Startup data flow

```mermaid
sequenceDiagram
  participant M as main()
  participant L as ContentLoader
  participant S as ContentStore
  participant B as Bundle
  M->>L: load(store)
  L->>S: cleanStaging(); readPointer()
  alt pointer exists
    L->>S: readPack(version) — sha256 of every file
    alt intact and validator OK
      L-->>M: downloaded content
    else damaged
      L->>S: rollback() → previous pack or none
      L->>S: retry once
    end
  end
  L->>B: loadBundled()
  L-->>M: bundled content
  M->>M: runApp()
  M-->>M: after first frame: autoCheckIfDue() (optional, background)
```

## 5. Storage decision

| Option | Decision | Reason |
|---|---|---|
| **Structured JSON (bundled + downloaded packs)** | ✅ Kept | The content is small (about 200 KB), read-only and versioned as a whole. Whole-pack replacement is the simplest atomic update. JSON is human-reviewable, and the validator already runs on it. |
| SQLite / Drift | ❌ Not needed | It would add native libraries, migrations and a second copy of the same data, with no query benefit for about 50 records. Reconsider only if content grows to thousands of records or needs full-text search. |
| SharedPreferences | ✅ Kept | Language, theme, text size, gender, and update status and timestamps |

The result is **one content format and one preference store**, with no additional storage technology.

## 6. Performance
- **Startup:** reads 4 JSON files and verifies their SHA-256 (about 200 KB, a few milliseconds). No network.
- **Automatic check:** at most once per 24 hours, after the first frame, and only if enabled *and* an update URL is configured. Each check makes one small request (`manifest.json`) when nothing has changed.
- **Downloads only what changed:** files identical to the active pack or to the bundled assets (compared by SHA-256) are reused, not downloaded.
- **Limits:** manifest 256 KB, each file 5 MB, at most 300 assets, and a 20 s timeout per request.
- **Memory:** content is parsed once. An automatic update is applied on the next launch, so the app never holds two copies in memory.
