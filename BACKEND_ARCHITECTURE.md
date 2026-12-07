# Backend Architecture — Hagidda Janaasada

> Phase 5 · 2026-11-27 · **Status: designed, NOT deployed.** No remote infrastructure was created.

> **Update 2026-12-07:** the schema moved to `backend/supabase/migrations/` and now backs the admin panel (`admin/`, see `ADMIN_PANEL_PLAN.md`). `content_admins` was replaced by `admin_profiles` + `admin_roles`; approval/publishing is enforced by a trigger (approver must be a scholar, publisher must be a different person), MFA is required for every admin, and an append-only `audit_log` records all changes. Setup steps: `admin/README.md`. Still not deployed.

## 1. Is a backend necessary?

**Not for the app to work.** All guidance is bundled. A remote location is needed **only** to deliver content corrections without releasing a new app version.

The update payload is a handful of static, immutable files. The app needs only **HTTPS GET of static files**: no API, no database queries, no accounts and no keys.

## 2. Options

| Option | Cost | Admin workflow | Fit |
|---|---|---|---|
| **A. Supabase Storage (public bucket) + tables for workflow** | Free tier expected to be sufficient: a pack is about 250 KB, so even 10,000 updates use about 2.5 GB of egress. *Prices and limits are not verified here; check supabase.com/pricing before deciding.* | Dashboard sign-in for admins, row-level security (RLS) roles: editor, scholar, publisher | ✅ **Recommended if you want a managed admin workflow** |
| **B. GitHub Pages / GitHub Releases** | Free | Commit `dist/content` to a repo; pull-request review | ✅ Simplest; good if the team already uses GitHub |
| C. Firebase Hosting | Free tier | Firebase CLI deploy | Works, but adds a second vendor |
| D. Custom server | Hosting cost plus maintenance | Must be built | ❌ Over-engineering |

The app code is **host-agnostic**: set `--dart-define=CONTENT_BASE_URL=<https URL>` at build time. Leaving it empty (the default) disables online updates completely.

## 3. Recommended design (Supabase, if approved)

```mermaid
flowchart LR
  subgraph Admins["Admins (dashboard / CLI) — never the app"]
    ED[Editor] -->|build_pack.js| PK[(dist/content)]
    SC[Scholar] -->|approves version| T
    PB[Publisher] -->|uploads files, sets published| ST
  end
  subgraph Supabase
    T[(content_versions<br/>content_admins<br/>RLS)]
    ST[(Storage bucket 'content'<br/>public read)]
  end
  APP[Mobile app<br/>no login, no keys] -- "HTTPS GET manifest.json<br/>+ versioned files" --> ST
```

- **Public users:** read-only, anonymous downloads from the public bucket. No registration, login, email, phone or profile.
- **Admins:** sign in to the Supabase dashboard (or an internal tool, never the mobile app). RLS limits each role:
  - editors may create drafts;
  - only **scholars** may approve;
  - only **publishers** may publish or upload.
  - A database constraint blocks `published` without `approved_by` and `approved_at`. **Limitation:** the constraint only checks that these columns are filled; the design does not stop a publisher from filling them. Enforce approval with a trigger or column privileges (or keep the publisher and scholar roles with different trusted people) before deploying.
- **Schema and policies:** `backend/supabase/schema.sql`. This is a design only and has not been applied.
- **Service-role key:** used only by the owner in the dashboard or CLI, **never** in the app or in the repository.

## 4. Setup instructions (after approval)
1. Create a Supabase project (free tier).
2. Run `backend/supabase/schema.sql` in the SQL editor.
3. Add admins: insert into `content_admins (user_id, role)` using the dashboard (service role).
4. **Publish a version** (only after scholar approval in the JSON):
   ```powershell
   node tool/publish/build_pack.js --min-app 1.0.0
   ```
   - The tool **refuses** if any item is not approved by a scholar.
   - Upload `dist/content/<version>/` to the `content` bucket, then upload `dist/content/manifest.json` **last**.
   - Record the version in `content_versions` with `status = 'published'`.
5. **Build the app** with the update URL:
   ```powershell
   flutter build appbundle --dart-define=CONTENT_BASE_URL=https://<project>.supabase.co/storage/v1/object/public/content
   ```
6. **Withdraw a version:** re-upload the previous `manifest.json`. Clients ignore manifests that are not newer, and already-updated clients keep their content until a newer valid version appears.

## 5. What was NOT done (requires your approval)
- No Supabase project, bucket or table was created.
- No URL is compiled into the app, so updates show as "not set up" in Settings.
- No paid service was enabled.
