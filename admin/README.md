# Hage Janaazo — App versions admin

A small tool for managing the app's store releases. Locally it runs on `127.0.0.1` with no sign-in. Online (Coolify) it requires a password.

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
- **Update rules (Android / iOS):** minimum build, latest build and store link that the app reads at launch from the public address `/api/app-versions?platform=android|ios`. Builds below the minimum show only the "Update needed" screen. Safety check: the minimum build can never be higher than the newest build marked **Available to users**, so nobody gets stuck on an update they cannot download. The answer is cached for 5 minutes.
- **Change history:** every add, edit, delete, version change and update-rule change, with old → new values.

## Building the app so it checks for updates
Add the admin address when building (from 1.0.1+4):
```powershell
flutter build appbundle --release --dart-define=UPDATE_API_URL=https://hagejanaazo.taagerso.com
```
Builds made without it never check.

## Where the data lives
`admin/data/app-releases.json`. Commit it with your release commits, so git keeps a full backup and history.

## Online: hagejanaazo.taagerso.com (Coolify)

Online the admin needs a password, keeps its records on a persistent volume, and **cannot** change `pubspec.yaml` (that button only appears in the local admin). "Code in this deployment" shows the version of the commit Coolify built.

### 1. Coolify: create the app
1. **+ New → Application → Public repository** (or your GitHub App): `https://github.com/ahmedgureey/janaazaapp`, branch `main`.
2. **Build pack:** Dockerfile. **Base directory:** `/`. **Dockerfile location:** `/Dockerfile` (the defaults; the file is at the repo root).
3. **Ports exposes:** `3000`.
4. **Domains:** `https://hagejanaazo.taagerso.com,https://www.hagejanaazo.taagerso.com` (Coolify gets the certificates). Under *Advanced*, set **Redirect** to non-www.
5. **Environment variables** (mark both as secret, *not* build variables):
   - `ADMIN_PASSWORD` = a long password (16+ characters)
   - `ADMIN_SESSION_SECRET` = 32+ random characters (e.g. `openssl rand -hex 32`)
6. **Persistent storage → + Add → Volume mount:** destination path `/data`. Without it, release records are lost on every redeploy.
7. **Deploy.** Health check uses `/api/health`. Without `ADMIN_PASSWORD` every page answers 503 on purpose and the container log says which setting is missing.

### 2. Cloudflare DNS (taagerso.com)
- `hagejanaazo` → already points to the Coolify server. Keep **SSL/TLS mode = Full (strict)**.
- Add `www.hagejanaazo`: type **A**, value = the same server IP as `hagejanaazo`, proxy **off (DNS only, grey cloud)**. Cloudflare's free certificate covers only one level (`*.taagerso.com`), so a proxied `www.hagejanaazo.taagerso.com` would show a certificate error. With DNS only, Coolify issues the certificate itself.

### Where the online data lives
`/data/app-releases.json` on the Coolify volume. On the first start it is copied from `admin/data/app-releases.json` in the repo; after that the online file is the one that changes. Back it up from Coolify now and then.

## Notes
- Locally the server listens on `127.0.0.1` only, so other devices on your network cannot open it.
- The earlier Supabase design (accounts, roles, audit log) is kept in `backend/` but is not used by this tool.
