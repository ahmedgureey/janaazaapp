# Production Readiness Scorecard — Hagidda Janaasada 1.0.0

> Independent audit, 2026-11-27. Scores reflect **verified evidence only**: code read, commands run and builds made in this audit. A high score in one category does not offset a P0 blocker in another.

| # | Category | Score | Evidence (verified) | Deductions |
|---|---|---|---|---|
| 1 | Architecture | **85** | Clean layers (domain/data/application/presentation); bundled JSON is the single format; no network at startup (read in `main.dart`); atomic pack store with rollback; no unnecessary services | −10: update packs not cryptographically signed (P1-3). −5: the independent review found 6 robustness defects in loader, store and controller (now fixed) |
| 2 | UI/UX | **70** | Consistent design tokens and components; no overflow at 320–800 px in 3 languages (widget tests); calm, focused screens; checked visually in the browser | −10: no real-device check. −10: Somali wording not reviewed by a native speaker. −5: disclaimer hidden in About (P2-8). −5: "continue where you left off" missing (P3-6) |
| 3 | Religious content integrity | **20** | 36 steps and 8 duas, all with Qur'an/hadith references; 91 of 97 distinct references checked online; Arabic copied verbatim; content files unchanged since they were written (1 git commit); store build hides unapproved content (tested) | −80: **0 items scholar-approved** (P0-1); 8 drafts with unresolved sources (P0-2); 6 references not read in full |
| 4 | Educational illustrations | **50** | 22 consistent, respectful SVGs (deceased always covered, no faces, no text); 3-language captions and alt text; offline; validator now checks links | −40: **0 approved**; each needs its step approved first. −10: 14 steps have none; symbolic only |
| 5 | Localization | **75** | 3 complete languages (key-parity test); Arabic RTL (tests); language persists after restart (test); Somali fallback delegates | −15: Somali and Arabic not native-reviewed. −10: no bundled Arabic font; diacritics not checked on devices |
| 6 | Navigation | **85** | Bottom navigation, category → overview → steps, Finish returns, references from chips; gender asked only where content differs (tests) | −10: no on-device usability test. −5: no resume |
| 7 | Offline reliability | **90** | Bundled first launch; 33 sync and recovery tests (interruption, corruption, rollback, tampered illustration, bundled-newer-than-download); 7 controller tests | −10: not exercised on a real phone in airplane mode |
| 8 | Backend security | **N/A → 60** | No backend deployed; no credentials anywhere (test); HTTPS-only client; RLS design | −25: unsigned manifests (P1-3). −15: approval constraint can be filled by a publisher (P2-9). Not deployed or tested |
| 9 | Performance | **75** | Content parse 6.4 ms, validate 1.1 ms, startup load 16 ms (test VM); 0 startup requests; assets 166 KB | −20: no device cold-start or frame profiling. −5: 52.5 MB universal APK (AAB splits are smaller) |
| 10 | Accessibility | **75** | Android/iOS tap-target, labelled-tap-target and WCAG contrast guideline tests pass in 3 languages; text scale up to 2×; slider and radios labelled | −20: no TalkBack/VoiceOver test on a device. −5: in-app scale capped at 1.4× |
| 11 | Code quality | **85** | `flutter analyze` clean; **112/112 tests pass**; independent review found 0 crashes in normal flows, and its 15 actionable findings are now fixed with tests | −10: several P3 items open. −5: test coverage of store-mode UI is thinner than review mode |
| 12 | Android release readiness | **35** | Release APK builds; targetSdk 36, minSdk 24; 16 KB aligned; label correct; INTERNET only; AAB refuses debug signing | −65: `com.example` ID (P0-3), no release key (P0-4), no device test (P0-5), and an empty store build (P0-1) |
| 13 | iOS release readiness | **15** | Icons (RGB, no alpha), launch screen, display name, export key, localizations, iOS 15 target set in config | −85: never built (no macOS), no signing, no privacy-manifest check, `com.example` bundle ID |

## Overall
- **Simple average: 63 / 100.**
- The average is **not** a release measure: five open P0 blockers make the release decision **NO GO** regardless of the score.

## What would raise the score most
1. Scholar approval of the content: categories 3, 4, 12 and the decision.
2. Final app ID and release key: category 12.
3. A device test pass (Android and iPhone, airplane mode, TalkBack/VoiceOver): categories 2, 6, 7, 9, 10.
4. A Mac build: category 13.
5. Manifest signing before enabling updates: categories 1 and 8.
