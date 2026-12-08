# Hage Janaazo — App versions admin

A small local tool for managing the app's store releases. It runs on your own computer only (`127.0.0.1`), needs no sign-in and no online service.

## Start it
```powershell
cd admin
npm install
npm run dev
```
Open http://127.0.0.1:3100

## What it does
- **Current code:** shows the version in `pubspec.yaml`, `appVersion` in `lib/core/constants.dart`, the app ID and the bundled content version.
- **Google Play tracks:** which build is on internal, closed, open testing and production.
- **All releases:** every build with platform, track, status, staged rollout %, release date, bundled content version, `.aab` file, store release notes (Somali, Arabic, English) and internal notes. Add, edit and delete records.
- **Checks:** warns when `pubspec.yaml` and `constants.dart` disagree, when the build number is lower than one already recorded, or when the current build has no record. Refuses a build number that was already used (stores never accept it twice).
- **Prepare the next version:** one click sets the next version in `pubspec.yaml` **and** `constants.dart` (new build only, patch, minor or major). The build number is always one higher than any build so far.
- **Change history:** every add, edit, delete and version change, with old → new values.

## Where the data lives
`admin/data/app-releases.json`. Commit it with your release commits, so git keeps a full backup and history.

## Notes
- The server listens on `127.0.0.1` only, so other devices on your network cannot open it.
- The earlier Supabase design (accounts, roles, audit log) is kept in `backend/` but is not used by this tool.
