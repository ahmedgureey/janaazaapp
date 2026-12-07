# Hage Janaazo — Admin panel

Web app for managing Hage Janaazo: admins, teams, content versions and the audit log. The mobile app never uses it. Plan: [`../ADMIN_PANEL_PLAN.md`](../ADMIN_PANEL_PLAN.md).

**Phase 1 (this code):** invite-only sign-in, required two-step sign-in (TOTP), invitation acceptance, roles, dashboard, my account. The database also has teams, invitations, content versions with the approve/publish rules, and the append-only audit log. Admin, team and audit screens come in phase 2.

## Stack
Next.js 16 (App Router, `proxy.ts`) · `@supabase/ssr` · Tailwind CSS 4 · Supabase (Auth, Postgres + RLS, Storage).

## Run locally
```powershell
cd admin
copy .env.example .env.local   # fill in URL + publishable key
npm install
npm run dev -- --port 3100
```

Only the **publishable (anon) key** goes in this app. The service-role key is never used here.

## Set up Supabase (one time, owner)
1. Create a Supabase project.
2. Apply the database from `backend/`:
   ```powershell
   cd backend
   npx supabase link --project-ref <your-project-ref>
   npx supabase db push
   ```
3. Authentication settings in the dashboard (same as `backend/supabase/config.toml`):
   - **Sign-ups:** turn off "Allow new users to sign up".
   - **MFA:** TOTP enabled.
   - **URL configuration:** Site URL = the admin panel's address; add `<site>/auth/confirm` to Redirect URLs.
   - **Email templates:** make the links point to the app:
     - Invite user: `{{ .SiteURL }}/auth/confirm?token_hash={{ .TokenHash }}&type=invite`
     - Reset password: `{{ .SiteURL }}/auth/confirm?token_hash={{ .TokenHash }}&type=recovery`
4. **First owner:** Authentication → Users → *Invite user* with your email. Then, in the SQL editor:
   ```sql
   select public.bootstrap_owner('you@example.com', 'Your Name');
   ```
   This works only once (while no owner exists).
5. Open the invite email, choose a password, and set up two-step sign-in.

### Inviting more admins (until the phase 2 screen exists)
As the owner, in the SQL editor:
```sql
insert into public.invitations (email, full_name, roles, invited_by)
values ('scholar@example.com', 'Sheikh …', '{scholar}', (select user_id from admin_profiles where email = 'you@example.com'));
```
Then Authentication → Users → *Invite user* with the same email. On first sign-in the invitation gives them their roles.

## How access works
1. Signed in? Otherwise → `/login`. (`proxy.ts`)
2. Invited or already an admin? Otherwise → `/no-access`. (`accept_invitation()`)
3. Two-step sign-in set up and used this session? Otherwise → `/mfa/enroll` or `/mfa/verify`.
4. Account active? Otherwise → `/no-access?reason=disabled`.

The database enforces the same rules: every admin policy requires `aal2` (MFA), so skipping the web checks gives no extra access.

## Roles
| Role | Can do |
|---|---|
| Owner | Manage admins, roles, teams, invitations |
| Editor | Create and edit draft content versions |
| Scholar | Approve versions (or take an approval back) |
| Publisher | Publish, withdraw and roll back versions; upload to the `content` bucket |
| Viewer | Read only |

Owner does **not** include scholar or publisher. The person who approves a version can never publish that same version.

## Audit log
Written by database triggers on every admin table, plus sign-in and two-step events from Supabase Auth itself (triggers on `auth.users` / `auth.mfa_factors`). Nobody can edit, delete or truncate it, not even the service role.

## Tests
Database rules (RLS, MFA, roles, approve/publish, audit log) are tested on an in-memory Postgres:
```powershell
cd backend
npm install
npm test
```
