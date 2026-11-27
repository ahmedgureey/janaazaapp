# Post-Launch Maintenance Plan — Hagidda Janaasada

> 2026-11-27. The plan avoids new services and recurring costs: the app works fully offline, and every procedure below uses the repository, `flutter test` and the existing tools.

## 1. Roles

| Role | Responsibility |
|---|---|
| **Scholar reviewer(s)** | Approve or reject religious content and illustrations (named in `verification.reviewers`) |
| **Somali language reviewer** | Wording of the UI and the content |
| **Maintainer (developer)** | Code, builds, tests, store submissions |
| **Owner** | Final release approval, store accounts, signing key custody |

## 2. Religious content corrections (highest priority)
1. **Report:** anyone may report an error to the support email. Record it with the step/dua ID, the language and the claim.
2. **Triage within 48 h:**
   - if it could mislead worship (wrong ruling, wrong Arabic), mark it **urgent**;
   - otherwise schedule it for the next content version.
3. **Fix:**
   - edit only the affected item in `assets/content/*.json`;
   - increase its `content_version` and update `last_updated`;
   - set its status back to `pending_verification`; it will disappear from store builds until it is re-approved;
   - increase `manifest.content_version` (for example `2027.01.15-1`).
4. **Validate:** run `flutter test`. The validator must report 0 errors.
5. **Approve:** a scholar signs off (status `approved`, reviewer with name, role and date).
6. **Ship:**
   - **Without a host (current set-up):** release an app update (increase the build number in `pubspec.yaml`).
   - **With an approved host:** run `node tool/publish/build_pack.js`, upload the version folder, then `manifest.json` **last**.
7. **Archive:** copy the previous JSON files to `content_history/<old-version>/`. Git also keeps the full history.

**Emergency withdrawal** of a wrong item:
1. Set it to `rejected`. It is then hidden in every build.
2. Release an app update, or publish a new pack. Online updates never downgrade, so a withdrawal is always a *new, higher* version.

## 3. Scholar-approved content additions
New topics (for example tayammum or infant funerals) follow the same flow. Use the open-question lists in `SCHOLAR_REVIEW_CHECKLIST.md` as the backlog. Illustrations are added only **after** the step is approved (`VISUAL_REVIEW_CHECKLIST.md`).

## 4. Translation improvements
- **UI labels:**
  1. edit `lib/l10n/app_so.arb`, `app_ar.arb` and `app_en.arb`;
  2. run `flutter gen-l10n` and `flutter test` (key parity is tested).
- **Content translations:** edit the `so`, `ar` and `en` fields in the JSON, then send them through the scholar flow (§2), because translations of religious text are religious content.

## 5. Illustration updates
1. Edit `tool/illustrations/generate.js` and run `node tool/illustrations/generate.js`. This regenerates the SVGs, the manifests and the prompts.
2. Run `flutter test`. The illustration tests check paths, matching, text-free SVGs and size.
3. Raster art (if commissioned): save WebP files next to the SVGs, update `file` and record the licence in `ASSET_MANIFEST.json`.

## 6. Bug fixes
- Reproduce the bug, add a failing test, fix it, run `flutter analyze` and `flutter test`, then release.
- Keep `CHANGELOG.md` up to date.
- **P0** (crash, wrong religious content shown, privacy problem): hotfix release.
- **P1–P3:** the next scheduled release.

## 7. Security updates
- **Before every release:**
  - run `flutter pub outdated` and `flutter pub upgrade`;
  - read the Flutter and Dart security announcements.
- **Before enabling online updates:** implement manifest signing (Ed25519 with an offline key and a public key pinned in the app). See `RELEASE_BLOCKERS.md` (P1-3).
- **Keys:** keep the upload keystore offline with a backup. If it is lost, use Play App Signing's upload-key reset.
- **Accounts:** enable 2FA on the Play Console, App Store Connect, GitHub and any hosting account.

## 8. Database maintenance
- **On device:** there is no SQL database. Packs are self-cleaning (only the active and previous pack are kept; staging is cleaned at startup).
- **Server side (only if Supabase is approved):**
  - keep the version registry (`content_versions`);
  - never delete published version folders, because older apps may still reference them;
  - review the `content_admins` roles every quarter.

## 9. Dependency updates
- **Quarterly:** run `flutter upgrade` (stable), then `flutter pub upgrade`, `flutter analyze`, `flutter test`, and the Android and iOS release builds.
- Avoid adding packages. Every new dependency needs a clear justification, as in Phases 1–6.

## 10. Android and iOS compatibility
| When | What |
|---|---|
| **Every August** | Google Play raises the target-API requirement. Update the Flutter / Android Gradle Plugin versions and confirm `targetSdk` |
| **Before 2027-02-01** | Confirm 16 KB page-size support for updates (the current APK passes `zipalign -P 16`) |
| **Every April** | Apple raises the minimum Xcode/SDK version (iOS 27 SDK and deployment target ≥ 15 from April 2027; the current target is 15.0) |
| **Each major OS release** | Smoke-test on the new Android and iOS versions (Arabic RTL, text scaling, TalkBack/VoiceOver) |

## 11. Content rollback and recovery
| Situation | What happens / what to do |
|---|---|
| Downloaded pack damaged on a phone | Automatic: every start re-verifies the hashes (content and illustrations), then rolls back to the previous pack and then to the bundled content |
| Update interrupted | Automatic: staging is deleted and the active pack is untouched |
| Wrong but valid pack published | Publish a corrected **higher** version. Phones also return to bundled content when an app update ships newer bundled content |
| App update with corrections | Automatic: bundled content that is the same or newer replaces older downloaded packs (since the independent audit fix) |
| Total recovery for one user | Reinstall the app (bundled content is always present) |
