# Hage Janaazo — App versions admin

One page that says which builds of the app may still be used. Locally it runs on `127.0.0.1` with no sign-in. Online (Coolify) it requires a password.

## Start it
```powershell
cd admin
npm install
npm run dev
```
Open http://127.0.0.1:3100

## What it does
For **Android** and **iOS**, one card each:
- **Latest build:** the newest build that is live in the store.
- **Force update (switch, on by default):** on = everyone below the latest build sees a full-screen update page and cannot go back or use the app until they update. Off = they get a card they can close.
- **Advanced: minimum build:** a floor that is forced even with the switch off (1 = nobody).
- **Store link:** where the Update button sends people (https only).
- **Update title / Update message:** your own words. Leave empty for the app's default text (Somali, Arabic or English).

The app reads this at launch from the public address `/api/app-versions?platform=android|ios`; the answer is cached for 5 minutes. Builds 1–3 have no update check and can never be forced. Build 4 understands only the forced update (no title/message, no card). From build 5 the app also remembers a forced update when offline and checks again whenever it comes back to the front.

Turn Force update on only after the new build is live in the store, or people are stuck on an update they cannot download.

## Building the app so it checks for updates
Add the admin address when building:
```powershell
flutter build appbundle --release --dart-define=UPDATE_API_URL=https://hagejanaazo.taagerso.com
```
Builds made without it never check.

## Where the data lives
`admin/data/app-releases.json` (locally, and as the default for a new server).

## Online: hagejanaazo.taagerso.com (Coolify)

Online the admin needs a password and keeps its rules on a persistent volume.

### 1. Coolify: create the app
1. **+ New → Application → Public repository** (or your GitHub App): `https://github.com/ahmedgureey/janaazaapp`, branch `main`.
2. **Build pack:** Dockerfile. **Base directory:** `/`. **Dockerfile location:** `/Dockerfile` (the defaults; the file is at the repo root).
3. **Ports exposes:** `3000`.
4. **Domains:** `https://hagejanaazo.taagerso.com,https://www.hagejanaazo.taagerso.com` (Coolify gets the certificates). Under *Advanced*, set **Redirect** to non-www.
5. **Environment variables** (mark both as secret, *not* build variables):
   - `ADMIN_PASSWORD` = a long password (16+ characters)
   - `ADMIN_SESSION_SECRET` = 32+ random characters (e.g. `openssl rand -hex 32`)
6. **Persistent storage → + Add → Volume mount:** destination path `/data`. Without it, saved rules are lost on every redeploy.
7. **Deploy.** Health check uses `/api/health`. Without `ADMIN_PASSWORD` every page answers 503 on purpose and the container log says which setting is missing.

### 2. Cloudflare DNS (taagerso.com)
- `hagejanaazo` → already points to the Coolify server. Keep **SSL/TLS mode = Full (strict)**.
- Add `www.hagejanaazo`: type **A**, value = the same server IP as `hagejanaazo`, proxy **off (DNS only, grey cloud)**. Cloudflare's free certificate covers only one level (`*.taagerso.com`), so a proxied `www.hagejanaazo.taagerso.com` would show a certificate error. With DNS only, Coolify issues the certificate itself.

### Where the online data lives
`/data/app-releases.json` on the Coolify volume. On the first start it is copied from `admin/data/app-releases.json` in the repo; after that the online file is the one that changes. Back it up from Coolify now and then.

## Notes
- Locally the server listens on `127.0.0.1` only, so other devices on your network cannot open it.
- The earlier Supabase design (accounts, roles, audit log) is kept in `backend/` but is not used by this tool.
