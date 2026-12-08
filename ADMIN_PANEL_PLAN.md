# Admin Panel Plan — Hage Janaazo

> 2026-12-07 · Based on release 1.0.0 (build 1), app ID `com.hage.janaazo` · **Status: plan only, nothing built or deployed.**

> **Scope change 2026-12-08:** the owner chose to keep the admin to **app versions only** (§3.6), as a local tool with no Supabase and no sign-in. It is built in `admin/` (see `admin/README.md`). The rest of this plan (content, review, admins, teams, audit log, app users) is on hold; the phase 1 Supabase schema stays in `backend/` unused.

## 0. What the app is today (and why it shapes this plan)

| Fact (from the code) | What it means for the admin panel |
|---|---|
| All content is bundled (`assets/content/*.json`) and works offline | The panel manages **content and releases**, not a live app database |
| Online updates download static files from `CONTENT_BASE_URL` (`lib/data/content_sync_service.dart`) | "Publishing" = upload a signed-off pack + `manifest.json` to a public bucket |
| Every item has `verification.status` (draft → pending_verification → verified → approved / rejected) and reviewers | The panel needs a **scholar review workflow** |
| `backend/supabase/schema.sql` designs `content_versions` + `content_admins` (editor / scholar / publisher) — **not deployed** | We extend this design instead of starting over |
| **No user accounts, no analytics** — and `PRIVACY_POLICY.md` + Play Data safety promise this | "App users" can only be shown as **anonymous counts** unless the policy changes (see §3.5) |
| Contact details and privacy URL are compiled into the app (`lib/core/constants.dart`) | They cannot be changed from the panel without a remote-config feature and a new app release |

**Check first:** was the 1.0.0 release built with `--dart-define=CONTENT_BASE_URL=…`? If not, 1.0.0 users can never receive content updates, and anything published from the panel only reaches builds that include the URL (1.0.1+).

## 1. Recommended stack

| Part | Choice | Why |
|---|---|---|
| Backend | **Supabase** (Auth, Postgres + RLS, Storage, Edge Functions) — **decided** | Already designed in `BACKEND_ARCHITECTURE.md`; free tier fits |
| Admin web app | **Next.js (React) + TypeScript + Tailwind/shadcn**, hosted on Vercel or Netlify | Fast to build tables/forms; separate from the mobile app |
| Pack building | Port `tool/publish/build_pack.js` into a Supabase **Edge Function** | Same rules as today (refuses unapproved content), runs server-side |
| Store data | Google Play Developer Reporting API (installs, ratings, crashes) via a scheduled Edge Function | User numbers without touching the app or the privacy promise |

Alternative: Flutter Web for the panel (reuses `models.dart` and `ContentValidator`), but tables/forms/auth are slower to build there. Recommendation stays Next.js.

## 2. Roles and permissions

| Role | Can do |
|---|---|
| **Owner / Super admin** | Everything; manage admins, teams, settings; cannot be removed by others |
| **Editor** | Create/edit content drafts (steps, duas, sources, illustrations), create draft versions |
| **Scholar** | Review content: verify / approve / reject with notes; approve content versions |
| **Publisher** | Build packs, publish / withdraw / roll back content versions; manage app-release records |
| **Viewer** | Read-only: dashboard, users stats, versions, audit log |

Rules enforced in the database (trigger, not just UI):
- A version can be published only if approved by a **scholar**, and the **approver ≠ publisher** (closes the gap noted in `BACKEND_ARCHITECTURE.md` §3).
- Nobody can edit an item they are also approving.
- MFA required for all admin accounts; invite-only sign-up (no public registration).

## 3. Modules (screens)

### 3.1 Dashboard
- Current live content version, its publish date and approver
- Live app version(s) per store, % of installs on latest build
- Installs / active devices / rating trend (from Play)
- Content health: counts of items by status (draft, pending, verified, approved, rejected)
- Pending work: items awaiting my review, versions awaiting approval
- Recent audit events

### 3.2 Content management
- **Steps**: list by category (preparation, ghusl, kafan, prayer, burial), gender, step order; edit So / Ar / En title + description, original text, classification, sources, illustration link
- **Duas**, **Sources** (books, hadith references, authenticity), **Illustrations** (upload SVG, preview, male/female variants)
- Side-by-side 3-language editor with Arabic RTL + tashkeel preview
- Live mobile preview (render the step as the app shows it)
- Validation on save — same checks as `ContentValidator` (IDs, translations, ordering, references, reviewers)
- Per-item history and diff between revisions

### 3.3 Review workflow (scholars)
- Queue: items in `pending_verification`
- Actions: verify, approve, reject, request changes — with required notes
- Reviewer name/role/date written into the item's `verification.reviewers` automatically

### 3.4 Content versions (online updates)
- List of versions `YYYY.MM.DD-N` with status draft → approved → published → withdrawn
- Create version from current approved content; set `min_app_version`; release notes
- Diff vs. previous version (what changed)
- **Build pack** (Edge Function) → checksums → upload files → upload `manifest.json` last
- **Withdraw / roll back**: re-publish the previous manifest in one click
- Export pack for bundling into the next store build (keeps store build and online content identical)

### 3.5 App users (anonymous)
The app has no accounts, so there is no list of people. Options:

| Option | What you see | App change? | Privacy policy change? |
|---|---|---|---|
| **A. Play Console data** (recommended) | Installs, uninstalls, active devices, country, Android version, app version, ratings & reviews, crash rate | No | No |
| **B. Update-check counts** | Daily `manifest.json` downloads from Storage logs ≈ devices with updates on, by app version (if sent in the URL) | Only for per-version counts | No (no personal data) — mention it anyway |
**Decided (2026-12-07): anonymous counts only — A + B.** No in-app analytics, no identifiers; the privacy policy's "no analytics, no tracking" promise stays as it is. Option B must stay a plain file download count (no device ID, no cookies); if the app version is added to the request URL, mention it in the privacy policy first.

### 3.6 App versions (store releases)
- Record per release: version name/code (e.g. 1.0.0+1), platform (Android/iOS), store status (internal / closed / production / rejected), rollout %, release date, release notes (So/Ar/En), bundled content version, min supported content schema
- Link to the release checklist (`RELEASE_CHECKLIST.md`) as a per-release checklist with ticks
- Optional later: **remote notice / "please update" message** — needs a small app change to read a `config.json` from the bucket

### 3.7 Admins & teams
- Invite admin by email, assign role(s), deactivate, force sign-out
- Teams: e.g. *Content team*, *Scholars board*, *Release team*, *Translators (So / Ar)*
- Team members, team lead, which categories/languages a team owns
- Last sign-in, MFA status per admin

### 3.8 Audit logs
- Append-only `audit_log` table, written by database triggers on every table + by Edge Functions (sign-in, publish, upload, role change)
- Fields: when, who (admin id + email), action, entity type/id, before → after (JSON diff), IP, user agent
- No UPDATE or DELETE allowed for anyone (RLS + revoked privileges); retention e.g. 2 years
- Filters (who, action, entity, date), detail view with diff, CSV export

### 3.9 Feedback / corrections inbox (optional)
Today corrections come by WhatsApp/email. Later: log each correction request in the panel, link it to the item and the version that fixed it.

### 3.10 Settings
- Storage bucket / `CONTENT_BASE_URL` info, Play API connection status
- Organisation info, admin security policy (MFA, session length)

## 4. Database additions (extending `backend/supabase/schema.sql`)

| Table | Purpose |
|---|---|
| `admin_profiles` | name, email, status (active/disabled), last_sign_in |
| `admin_roles` | admin ↔ role (many roles allowed); replaces single-role `content_admins` |
| `teams`, `team_members` | teams and membership (lead / member) |
| `invitations` | pending invites, expiry |
| `content_items` | one row per step/dua/source/illustration, current JSON + status |
| `content_item_revisions` | every saved revision (for history and diff) |
| `reviews` | scholar decisions with notes |
| `content_versions` | as designed + `release_notes`, `created_by`, `approved_by_id`, `published_by_id` |
| `app_releases` | store releases (§3.6) |
| `store_stats_daily` | imported Play metrics |
| `audit_log` | append-only (§3.8) |

All tables: RLS on; service-role key only inside Edge Functions, never in the browser or the repo.

## 5. Delivery phases

| Phase | Scope | Result |
|---|---|---|
| **1. Foundation** ✅ code done 2026-12-07, not deployed | Schema + RLS + audit triggers (`backend/supabase/migrations/`), admin auth (invite-only, MFA), Next.js shell (`admin/`), roles | Admins can sign in; every change is logged |
| **2. Admins, teams, audit log screens** | §3.7, §3.8 | Manage the team and see who did what |
| **3. Content + review** | Import current `assets/content/*.json` into `content_items`; editor; scholar queue | Content is edited and approved in the panel |
| **4. Versions & publishing** | Build-pack Edge Function, publish/withdraw/rollback, export for app bundle | Corrections reach users without a new app release |
| **5. App versions + users stats** | §3.6, Play Reporting import, update-check counts, dashboard | Dashboard with releases and anonymous usage |
| **6. Optional** | Remote notice/force-update config (app change), feedback inbox | Only after decisions in §6 |

## 6. Decisions needed from you
1. ~~App users~~ — **decided:** anonymous counts only (Play Console data + update-check counts). No in-app analytics.
2. ~~Backend~~ — **decided (2026-12-07):** Supabase.
3. **Was 1.0.0 built with `CONTENT_BASE_URL`?** If not, plan a 1.0.1 that includes it before publishing content online.
4. **Who are the first admins** and which roles (at least one scholar and one separate publisher)?
5. **Remote "please update" notice:** wanted? (Requires an app update.)
