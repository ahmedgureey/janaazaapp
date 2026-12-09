-- SUPERSEDED 2026-12-09: the app now reads update rules from the admin at
-- https://hagejanaazo.taagerso.com/api/app-versions (admin → Update rules).
-- Kept for reference only; do not deploy.
--
-- Hage Janaazo: forced app updates (NOT deployed yet).
--
-- The app reads one row per platform at launch (lib/data/app_update_check.dart).
-- When the app's build number is lower than min_build, it shows only the
-- "Update needed" screen with a button to the store. Offline or on any error
-- the app keeps working.
--
-- The app only calls this table when the build was made with:
--   --dart-define=UPDATE_API_URL=https://<project-ref>.supabase.co
--   --dart-define=UPDATE_API_KEY=<publishable key>
-- Builds made without them never check (version 1.0.0+1 is one of them).

-- 1. Setup (run once) -------------------------------------------------------
create table if not exists public.app_versions (
  platform    text primary key check (platform in ('android', 'ios')),
  min_build   int  not null check (min_build >= 1),
  store_url   text not null
                check (store_url ~ '^https://' and store_url !~ 'REPLACE'),
  updated_at  timestamptz not null default now()
);

alter table public.app_versions enable row level security;

-- Anyone may read (the app has no accounts). Nobody may write through the
-- API: change rows in the Supabase SQL editor or dashboard only.
drop policy if exists "app_versions are public" on public.app_versions;
create policy "app_versions are public"
  on public.app_versions for select
  to anon, authenticated
  using (true);

grant select on public.app_versions to anon, authenticated;

-- Replace REPLACE_WITH_APP_STORE_ID with the number from App Store Connect
-- (App Information → Apple ID). The insert fails until you do.
insert into public.app_versions (platform, min_build, store_url) values
  ('android', 1, 'https://play.google.com/store/apps/details?id=com.hage.janaazo'),
  ('ios',     1, 'https://apps.apple.com/app/idREPLACE_WITH_APP_STORE_ID')
on conflict (platform) do nothing;

-- 2. Force an update (run after the new version is live in the store) ------
-- Set min_build to the new build number, the "+N" in pubspec.yaml.
-- Users with a lower build must update. Run each one only when that
-- platform's new version is approved and live, or users get stuck.

-- Android users must update to build 1 (version 1.0.0+1):
update public.app_versions set min_build = 1, updated_at = now() where platform = 'android';

-- iOS users must update to build 1 (version 1.0.0+1):
update public.app_versions set min_build = 1, updated_at = now() where platform = 'ios';

-- 3. Check ------------------------------------------------------------------
select platform, min_build, store_url, updated_at from public.app_versions order by platform;
