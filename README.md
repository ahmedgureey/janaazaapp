# Hagidda Janaasada

A free, offline-first Flutter app that guides families and volunteers step by step through Islamic funeral procedures: washing, shrouding, the funeral prayer, duas and burial. It is in **Somali (default), Arabic (RTL) and English**, with separate male and female guidance where the procedures differ.

> **Release status: NOT READY FOR RELEASE.** The religious content is researched and referenced, but **no item has been approved by a scholar yet**, so store builds intentionally show "Content under review". See `FINAL_INDEPENDENT_AUDIT.md`, `RELEASE_BLOCKERS.md` and `RELEASE_CHECKLIST.md`.

## Features
- Guidance in 5 categories, with step-by-step navigation, progress and a male/female choice.
- Graded references for every step (Qur'an, hadith number and grade, fiqh sources) and the differences between the four schools.
- Duas with the verbatim Arabic and their meanings.
- 22 respectful, symbolic illustrations with trilingual captions.
- Works completely offline. Optional, verified content updates over HTTPS.
- No accounts, ads, analytics or tracking.

## Project layout
```
lib/
  core/          theme tokens, l10n setup, constants
  domain/        immutable models (steps, duas, sources, illustrations)
  data/          repository, loader, validator, on-device pack store, sync service
  application/   app settings and update controller (ChangeNotifier)
  presentation/  screens and reusable components
  l10n/          app_so.arb (template), app_ar.arb, app_en.arb
assets/content/        bundled content pack (JSON) — the source of truth
assets/illustrations/  SVG diagrams + illustrations.json
tool/                  illustration/icon generators, publish tool, perf script, web preview server
backend/supabase/      optional backend design (not deployed)
test/                  112 automated tests
```

## Common commands
```powershell
flutter pub get
flutter analyze
flutter test
```

Reviewer build (shows unapproved content, clearly labelled):
```powershell
flutter run --dart-define=SHOW_DRAFT_CONTENT=true
```

Web preview of a reviewer build:
```powershell
flutter build web --profile --dart-define=SHOW_DRAFT_CONTENT=true
```
```powershell
dart run tool/serve_web.dart build/web 8090
```

Regenerate illustrations and icons:
```powershell
node tool/illustrations/generate.js
```
```powershell
flutter test tool/icons/generate_icons_test.dart
```

Release builds are described in `ANDROID_RELEASE_GUIDE.md` and `IOS_RELEASE_GUIDE.md`.

## Documentation
| Topic | Files |
|---|---|
| Plan | `REQUIREMENTS.md`, `SCREEN_FLOW.md`, `DATA_MODEL.md`, `IMPLEMENTATION_ROADMAP.md` |
| Content | `ISLAMIC_CONTENT_AUDIT.md`, `ISLAMIC_SOURCES.md`, `CONTENT_VERIFICATION_REPORT.md`, `SCHOLAR_REVIEW_CHECKLIST.md` |
| Illustrations | `ILLUSTRATION_GUIDELINES.md`, `ILLUSTRATION_PROMPTS.md`, `ASSET_MANIFEST.json`, `VISUAL_REVIEW_CHECKLIST.md` |
| Architecture | `OFFLINE_ARCHITECTURE.md`, `DATABASE_SCHEMA.md`, `BACKEND_ARCHITECTURE.md`, `CONTENT_SYNC.md`, `SECURITY_GUIDELINES.md` |
| Final audit | `FINAL_INDEPENDENT_AUDIT.md`, `PRODUCTION_READINESS_SCORECARD.md`, `RELEASE_BLOCKERS.md`, `POST_LAUNCH_MAINTENANCE.md` |
| Release | `FINAL_AUDIT_REPORT.md`, `QA_TEST_REPORT.md`, `BUG_FIX_REPORT.md`, `PERFORMANCE_REPORT.md`, `SECURITY_AUDIT.md`, `PRIVACY_POLICY.md`, `ANDROID_RELEASE_GUIDE.md`, `IOS_RELEASE_GUIDE.md`, `STORE_LISTING.md`, `RELEASE_CHECKLIST.md`, `CHANGELOG.md` |

## Important rule
Religious content may be marked `approved` only by a named scholar reviewer. The validator, the publish tool and the app all enforce this.
