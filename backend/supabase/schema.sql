-- Hagidda Janaasada — OPTIONAL Supabase backend (design only, NOT deployed).
-- Apply only after owner approval: see BACKEND_ARCHITECTURE.md.
--
-- Model: the app never queries tables. It downloads static, immutable files
-- (manifest.json + versioned pack files) from a PUBLIC Storage bucket over
-- HTTPS. Tables exist only so administrators can track versions and the
-- approval / publication workflow. No end-user accounts exist.

-- 1. Version registry -------------------------------------------------------
create table if not exists public.content_versions (
  version          text primary key check (version ~ '^\d{4}\.\d{2}\.\d{2}-\d+$'),
  schema_version   int  not null,
  min_app_version  text not null default '1.0.0',
  status           text not null default 'draft'
                     check (status in ('draft', 'approved', 'published', 'withdrawn')),
  approved_by      text,          -- scholar name, required before publishing
  approved_at      timestamptz,
  published_at     timestamptz,
  manifest         jsonb,         -- copy of the uploaded manifest.json
  notes            text,
  created_at       timestamptz not null default now(),
  constraint publish_requires_approval
    check (status <> 'published' or (approved_by is not null and approved_at is not null))
);

-- 2. Administrators (people who may upload/publish) ------------------------
-- Admins sign in to the Supabase dashboard / an admin tool, NEVER the app.
create table if not exists public.content_admins (
  user_id uuid primary key references auth.users (id) on delete cascade,
  role    text not null check (role in ('editor', 'scholar', 'publisher'))
);

create or replace function public.is_content_admin(required text default null)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.content_admins a
    where a.user_id = auth.uid() and (required is null or a.role = required)
  );
$$;

-- 3. Row-level security ----------------------------------------------------
alter table public.content_versions enable row level security;
alter table public.content_admins   enable row level security;

-- Public (anon) may read only PUBLISHED versions — useful for a status page.
create policy "public reads published versions"
  on public.content_versions for select
  to anon, authenticated
  using (status = 'published');

-- Admins may read everything and create drafts.
create policy "admins read all versions"
  on public.content_versions for select to authenticated
  using (public.is_content_admin());
create policy "editors create drafts"
  on public.content_versions for insert to authenticated
  with check (public.is_content_admin() and status = 'draft');

-- Only scholars may approve; only publishers may publish/withdraw.
create policy "scholars approve"
  on public.content_versions for update to authenticated
  using (public.is_content_admin('scholar'))
  with check (status in ('draft', 'approved'));
create policy "publishers publish"
  on public.content_versions for update to authenticated
  using (public.is_content_admin('publisher'))
  with check (status in ('published', 'withdrawn'));

-- content_admins is managed with the service role from the dashboard only.
create policy "admins see own role"
  on public.content_admins for select to authenticated
  using (user_id = auth.uid());

-- 4. Storage bucket --------------------------------------------------------
-- Public, read-only bucket holding manifest.json and <version>/... files.
insert into storage.buckets (id, name, public)
values ('content', 'content', true)
on conflict (id) do nothing;

-- Anyone may download (public bucket). Only publishers may write.
create policy "publishers upload content"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'content' and public.is_content_admin('publisher'));
create policy "publishers replace content"
  on storage.objects for update to authenticated
  using (bucket_id = 'content' and public.is_content_admin('publisher'));
create policy "publishers delete content"
  on storage.objects for delete to authenticated
  using (bucket_id = 'content' and public.is_content_admin('publisher'));

-- The app is built with:
--   --dart-define=CONTENT_BASE_URL=https://<project>.supabase.co/storage/v1/object/public/content
-- No API key of any kind is compiled into the app.
