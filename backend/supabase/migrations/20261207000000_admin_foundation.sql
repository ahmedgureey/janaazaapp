-- Hage Janaazo admin panel — Phase 1: foundation.
-- Admin accounts, roles, teams, invitations, content versions, storage
-- policies and an append-only audit log. Replaces the undeployed design in
-- backend/supabase/schema.sql (content_admins → admin_profiles + admin_roles).
--
-- Security model
--   * The mobile app never uses this database (it downloads public files).
--   * Admins sign in to the admin web app only. Public sign-up is OFF;
--     accounts exist only through invitations.
--   * Every admin read/write requires MFA (JWT aal = 'aal2').
--   * Approving and publishing are enforced by triggers, not only by RLS:
--     only a scholar approves, only a publisher publishes, and the publisher
--     must be a different person from the approver.
--   * audit_log is append-only for everyone except the database owner.

-- =========================================================================
-- 1. Types and admin accounts
-- =========================================================================

create type public.admin_role as enum ('owner', 'editor', 'scholar', 'publisher', 'viewer');

create table public.admin_profiles (
  user_id         uuid primary key references auth.users (id) on delete cascade,
  email           text not null,
  full_name       text not null default '',
  status          text not null default 'active' check (status in ('active', 'disabled')),
  created_at      timestamptz not null default now(),
  last_sign_in_at timestamptz
);
create unique index admin_profiles_email_key on public.admin_profiles (lower(email));

create table public.admin_roles (
  user_id    uuid not null references public.admin_profiles (user_id) on delete cascade,
  role       public.admin_role not null,
  granted_by uuid references auth.users (id) on delete set null,
  granted_at timestamptz not null default now(),
  primary key (user_id, role)
);

create table public.teams (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (length(trim(name)) between 2 and 80),
  description text not null default '',
  created_by  uuid references auth.users (id) on delete set null,
  created_at  timestamptz not null default now()
);
create unique index teams_name_key on public.teams (lower(name));

create table public.team_members (
  team_id  uuid not null references public.teams (id) on delete cascade,
  user_id  uuid not null references public.admin_profiles (user_id) on delete cascade,
  is_lead  boolean not null default false,
  added_by uuid references auth.users (id) on delete set null,
  added_at timestamptz not null default now(),
  primary key (team_id, user_id)
);

create table public.invitations (
  id          uuid primary key default gen_random_uuid(),
  email       text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  full_name   text not null default '',
  roles       public.admin_role[] not null check (cardinality(roles) between 1 and 5),
  team_id     uuid references public.teams (id) on delete set null,
  invited_by  uuid references auth.users (id) on delete set null,
  created_at  timestamptz not null default now(),
  expires_at  timestamptz not null default now() + interval '7 days',
  accepted_at timestamptz,
  revoked_at  timestamptz
);
-- At most one open invitation per email.
create unique index invitations_open_email_key on public.invitations (lower(email))
  where accepted_at is null and revoked_at is null;

-- =========================================================================
-- 2. Helper functions (security definer: they read tables RLS would hide)
-- =========================================================================

-- True when the caller signed in with MFA in this session.
create or replace function public.has_mfa()
returns boolean language sql stable as $$
  select coalesce(auth.jwt() ->> 'aal', '') = 'aal2';
$$;

-- Active admin? `uid` defaults to the caller. For the caller, MFA is required.
create or replace function public.is_admin(uid uuid default null)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.admin_profiles p
    where p.user_id = coalesce(uid, auth.uid()) and p.status = 'active'
  ) and (uid is not null or public.has_mfa());
$$;

-- Active admin holding `required`? Roles are exact: owner does not imply
-- scholar or publisher, so separation of duties holds for owners too.
create or replace function public.has_role(required public.admin_role, uid uuid default null)
returns boolean language sql stable security definer set search_path = public as $$
  select public.is_admin(uid) and exists (
    select 1 from public.admin_roles r
    where r.user_id = coalesce(uid, auth.uid()) and r.role = required
  );
$$;

-- =========================================================================
-- 3. Content versions (online content packs)
-- =========================================================================

create table public.content_versions (
  version          text primary key check (version ~ '^\d{4}\.\d{2}\.\d{2}-\d{1,6}$'),
  schema_version   int  not null,
  min_app_version  text not null default '1.0.0' check (min_app_version ~ '^\d{1,4}(\.\d{1,4}){0,3}$'),
  status           text not null default 'draft'
                     check (status in ('draft', 'approved', 'published', 'withdrawn')),
  manifest         jsonb,
  release_notes    text not null default '',
  notes            text not null default '',
  created_by       uuid references auth.users (id) on delete set null,
  created_at       timestamptz not null default now(),
  approved_by      text,              -- scholar's name as shown in records
  approved_by_id   uuid references auth.users (id) on delete set null,
  approved_at      timestamptz,
  published_by_id  uuid references auth.users (id) on delete set null,
  published_at     timestamptz,
  withdrawn_by_id  uuid references auth.users (id) on delete set null,
  withdrawn_at     timestamptz,
  constraint publish_requires_approval check (
    status not in ('approved', 'published', 'withdrawn')
    or status = 'withdrawn' and approved_at is null
    or (approved_by is not null and approved_by_id is not null and approved_at is not null)
  ),
  constraint publisher_is_not_approver check (published_by_id is null or published_by_id <> approved_by_id)
);

-- Allowed transitions (actor = auth.uid(); null actor = owner/service role):
--   draft     → draft      editor     edit manifest / notes
--   draft     → approved   scholar    approver is recorded from the actor
--   draft     → withdrawn  editor     discard a draft
--   approved  → draft      scholar    take back an approval
--   approved  → published  publisher  must not be the approver
--   published → withdrawn  publisher
--   withdrawn → published  publisher  rollback; must not be the approver
create or replace function public.content_versions_guard()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  actor uuid := auth.uid();
  actor_name text;
begin
  if tg_op = 'INSERT' then
    if new.status <> 'draft' then
      raise exception 'new versions must start as draft';
    end if;
    if actor is not null and not public.has_role('editor') then
      raise exception 'only editors create versions';
    end if;
    new.created_by := coalesce(actor, new.created_by);
    new.created_at := now();
    new.approved_by := null; new.approved_by_id := null; new.approved_at := null;
    new.published_by_id := null; new.published_at := null;
    new.withdrawn_by_id := null; new.withdrawn_at := null;
    return new;
  end if;

  -- UPDATE
  if new.version <> old.version or new.created_by is distinct from old.created_by
     or new.created_at <> old.created_at then
    raise exception 'version, created_by and created_at cannot change';
  end if;
  if old.status <> 'draft' and (
       new.manifest is distinct from old.manifest
       or new.schema_version <> old.schema_version
       or new.min_app_version <> old.min_app_version) then
    raise exception 'manifest, schema_version and min_app_version are frozen after approval';
  end if;

  -- Server-controlled columns: start from the old values.
  new.approved_by_id := old.approved_by_id;  new.approved_at := old.approved_at;
  new.published_by_id := old.published_by_id; new.published_at := old.published_at;
  new.withdrawn_by_id := old.withdrawn_by_id; new.withdrawn_at := old.withdrawn_at;

  if old.status = 'draft' and new.status = 'draft' then
    if actor is not null and not public.has_role('editor') then
      raise exception 'only editors edit drafts';
    end if;
    new.approved_by := null;

  elsif old.status = 'draft' and new.status = 'approved' then
    if actor is null then
      raise exception 'approval must be made by a signed-in scholar';
    end if;
    if not public.has_role('scholar') then
      raise exception 'only scholars approve versions';
    end if;
    select nullif(trim(full_name), '') into actor_name from public.admin_profiles where user_id = actor;
    new.approved_by := coalesce(nullif(trim(new.approved_by), ''), actor_name);
    if new.approved_by is null then
      raise exception 'approver name is required (set your full name)';
    end if;
    new.approved_by_id := actor;
    new.approved_at := now();

  elsif old.status = 'draft' and new.status = 'withdrawn' then
    if actor is not null and not public.has_role('editor') then
      raise exception 'only editors discard drafts';
    end if;
    new.approved_by := null;
    new.withdrawn_by_id := actor;
    new.withdrawn_at := now();

  elsif old.status = 'approved' and new.status = 'draft' then
    if actor is not null and not public.has_role('scholar') then
      raise exception 'only scholars take back an approval';
    end if;
    new.approved_by := null; new.approved_by_id := null; new.approved_at := null;

  elsif (old.status = 'approved' or old.status = 'withdrawn') and new.status = 'published' then
    if actor is null then
      raise exception 'publishing must be made by a signed-in publisher';
    end if;
    if not public.has_role('publisher') then
      raise exception 'only publishers publish versions';
    end if;
    if old.approved_by_id is null then
      raise exception 'version was never approved by a scholar';
    end if;
    if actor = old.approved_by_id then
      raise exception 'the approver cannot also publish the same version';
    end if;
    new.approved_by := old.approved_by;
    new.published_by_id := actor;
    new.published_at := now();
    new.withdrawn_by_id := null; new.withdrawn_at := null;

  elsif old.status = 'published' and new.status = 'withdrawn' then
    if actor is not null and not public.has_role('publisher') then
      raise exception 'only publishers withdraw versions';
    end if;
    new.approved_by := old.approved_by;
    new.withdrawn_by_id := actor;
    new.withdrawn_at := now();

  elsif new.status = old.status then
    -- Notes / release notes only.
    if actor is not null and not (public.has_role('editor') or public.has_role('scholar') or public.has_role('publisher')) then
      raise exception 'not allowed';
    end if;
    new.approved_by := old.approved_by;

  else
    raise exception 'transition % → % is not allowed', old.status, new.status;
  end if;

  return new;
end;
$$;

create trigger content_versions_guard
  before insert or update on public.content_versions
  for each row execute function public.content_versions_guard();

-- =========================================================================
-- 4. Guards for admins and roles
-- =========================================================================

-- Keep at least one active owner, and never let anyone remove their own
-- owner role or disable themselves (prevents lock-out by mistake).
create or replace function public.admin_owner_guard()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  remaining int;
begin
  if tg_table_name = 'admin_roles' then
    if old.role <> 'owner' then return old; end if;
    if old.user_id = auth.uid() then
      raise exception 'you cannot remove your own owner role';
    end if;
  elsif tg_table_name = 'admin_profiles' then
    if not (old.status = 'active' and new.status = 'disabled') then return new; end if;
    if old.user_id = auth.uid() then
      raise exception 'you cannot disable your own account';
    end if;
    if not exists (select 1 from public.admin_roles where user_id = old.user_id and role = 'owner') then
      return new;
    end if;
  end if;

  select count(*) into remaining
  from public.admin_roles r join public.admin_profiles p using (user_id)
  where r.role = 'owner' and p.status = 'active' and r.user_id <> old.user_id;
  if remaining = 0 then
    raise exception 'at least one active owner must remain';
  end if;
  return coalesce(new, old);
end;
$$;

create trigger admin_roles_owner_guard
  before delete on public.admin_roles
  for each row execute function public.admin_owner_guard();
create trigger admin_profiles_owner_guard
  before update of status on public.admin_profiles
  for each row execute function public.admin_owner_guard();

-- Profiles: only status and full_name may change through the API.
create or replace function public.admin_profiles_guard()
returns trigger language plpgsql as $$
begin
  if new.user_id <> old.user_id or new.email <> old.email or new.created_at <> old.created_at then
    raise exception 'user_id, email and created_at cannot change';
  end if;
  return new;
end;
$$;
create trigger admin_profiles_guard
  before update on public.admin_profiles
  for each row execute function public.admin_profiles_guard();

-- =========================================================================
-- 5. Audit log (append-only)
-- =========================================================================

create table public.audit_log (
  id          bigint generated always as identity primary key,
  occurred_at timestamptz not null default now(),
  actor_id    uuid,
  actor_email text,
  action      text not null,          -- insert | update | delete | auth.* | custom
  entity_type text not null,          -- table name or 'auth'
  entity_id   text,
  old_data    jsonb,
  new_data    jsonb,
  ip          text,
  user_agent  text,
  metadata    jsonb not null default '{}'::jsonb
);
create index audit_log_occurred_at_idx on public.audit_log (occurred_at desc);
create index audit_log_actor_idx on public.audit_log (actor_id, occurred_at desc);
create index audit_log_entity_idx on public.audit_log (entity_type, entity_id, occurred_at desc);

-- Request headers set by PostgREST; null outside an API request.
create or replace function public.request_header(name text)
returns text language plpgsql stable as $$
begin
  return nullif(current_setting('request.headers', true), '')::jsonb ->> name;
exception when others then
  return null;
end;
$$;

create or replace function public.write_audit(
  p_action text, p_entity_type text, p_entity_id text,
  p_old jsonb, p_new jsonb, p_metadata jsonb default '{}'::jsonb, p_actor uuid default null
) returns void language plpgsql security definer set search_path = public as $$
declare
  v_actor uuid := coalesce(p_actor, auth.uid());
  v_email text;
begin
  select email into v_email from auth.users where id = v_actor;
  insert into public.audit_log (actor_id, actor_email, action, entity_type, entity_id,
                                old_data, new_data, ip, user_agent, metadata)
  values (v_actor, v_email, p_action, p_entity_type, p_entity_id, p_old, p_new,
          split_part(coalesce(public.request_header('x-forwarded-for'), ''), ',', 1),
          public.request_header('user-agent'),
          coalesce(p_metadata, '{}'::jsonb));
end;
$$;

-- Row trigger for audited tables. TG_ARGV[0] = primary-key expression column
-- list (comma separated); TG_ARGV[1] = optional comma-separated columns whose
-- changes alone are not worth logging (e.g. last_sign_in_at).
create or replace function public.audit_row()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  o jsonb := case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) end;
  n jsonb := case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) end;
  keys text[] := string_to_array(tg_argv[0], ',');
  ignored text[] := coalesce(string_to_array(nullif(tg_argv[1], ''), ','), '{}');
  src jsonb := coalesce(n, o);
  id_text text;
begin
  if tg_op = 'UPDATE' and (o - ignored) = (n - ignored) then
    return new;
  end if;
  select string_agg(src ->> u.key, ':' order by u.ord) into id_text
  from unnest(keys) with ordinality as u(key, ord);
  -- Never copy big blobs into the log.
  if o ? 'manifest' then o := jsonb_set(o, '{manifest}', to_jsonb(md5(coalesce(o ->> 'manifest', '')))); end if;
  if n ? 'manifest' then n := jsonb_set(n, '{manifest}', to_jsonb(md5(coalesce(n ->> 'manifest', '')))); end if;
  perform public.write_audit(lower(tg_op), tg_table_name, id_text, o, n);
  return coalesce(new, old);
end;
$$;

create trigger audit_admin_profiles after insert or update or delete on public.admin_profiles
  for each row execute function public.audit_row('user_id', 'last_sign_in_at');
create trigger audit_admin_roles after insert or update or delete on public.admin_roles
  for each row execute function public.audit_row('user_id,role');
create trigger audit_teams after insert or update or delete on public.teams
  for each row execute function public.audit_row('id');
create trigger audit_team_members after insert or update or delete on public.team_members
  for each row execute function public.audit_row('team_id,user_id');
create trigger audit_invitations after insert or update or delete on public.invitations
  for each row execute function public.audit_row('id');
create trigger audit_content_versions after insert or update or delete on public.content_versions
  for each row execute function public.audit_row('version');

-- Append-only: block UPDATE, DELETE and TRUNCATE for every role.
create or replace function public.audit_log_immutable()
returns trigger language plpgsql as $$
begin
  raise exception 'audit_log is append-only';
end;
$$;
create trigger audit_log_no_update before update or delete on public.audit_log
  for each row execute function public.audit_log_immutable();
create trigger audit_log_no_truncate before truncate on public.audit_log
  for each statement execute function public.audit_log_immutable();

-- Server-side sign-in and MFA events (written by Supabase Auth itself, so
-- they cannot be faked or skipped by the browser).
create or replace function public.audit_auth_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.last_sign_in_at is distinct from old.last_sign_in_at then
    update public.admin_profiles set last_sign_in_at = new.last_sign_in_at where user_id = new.id;
    perform public.write_audit('auth.sign_in', 'auth', new.id::text, null, null,
                               jsonb_build_object('email', new.email), new.id);
  end if;
  return new;
end;
$$;
create trigger audit_auth_user after update on auth.users
  for each row execute function public.audit_auth_user();

create or replace function public.audit_auth_mfa()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  f record;
  act text;
begin
  if tg_op = 'DELETE' then f := old; else f := new; end if;
  if tg_op = 'INSERT' then act := 'auth.mfa_enrolling';
  elsif tg_op = 'DELETE' then act := 'auth.mfa_removed';
  elsif new.status::text = 'verified' and old.status::text <> 'verified' then act := 'auth.mfa_enrolled';
  else return new;
  end if;
  perform public.write_audit(act, 'auth', f.user_id::text, null, null,
                             jsonb_build_object('factor_type', f.factor_type::text, 'factor_id', f.id), f.user_id);
  return coalesce(new, old);
end;
$$;
create trigger audit_auth_mfa after insert or update or delete on auth.mfa_factors
  for each row execute function public.audit_auth_mfa();

-- Custom events from the admin app (e.g. 'auth.sign_out'). Only active
-- admins; action names are limited so the log cannot be filled with noise.
create or replace function public.log_admin_event(p_action text, p_metadata jsonb default '{}'::jsonb)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin(auth.uid()) then
    raise exception 'not an admin';
  end if;
  if p_action not in ('auth.sign_out', 'auth.password_changed') then
    raise exception 'unknown event %', p_action;
  end if;
  if pg_column_size(p_metadata) > 2048 then
    raise exception 'metadata too large';
  end if;
  perform public.write_audit(p_action, 'auth', auth.uid()::text, null, null, p_metadata);
end;
$$;

-- =========================================================================
-- 6. Invitations and owner bootstrap
-- =========================================================================

-- Called by an invited user after setting a password (aal1 is enough: the
-- invitation is bound to the email address they just proved).
create or replace function public.accept_invitation()
returns boolean language plpgsql security definer set search_path = public as $$
declare
  uid uuid := auth.uid();
  v_email text;
  inv public.invitations;
  r public.admin_role;
begin
  if uid is null then raise exception 'not signed in'; end if;
  select email into v_email from auth.users where id = uid and email_confirmed_at is not null;
  if v_email is null then return false; end if;
  if exists (select 1 from public.admin_profiles where user_id = uid) then return true; end if;

  select * into inv from public.invitations
  where lower(email) = lower(v_email) and accepted_at is null and revoked_at is null and expires_at > now()
  order by created_at desc limit 1
  for update;
  if not found then return false; end if;

  insert into public.admin_profiles (user_id, email, full_name) values (uid, v_email, inv.full_name);
  foreach r in array inv.roles loop
    insert into public.admin_roles (user_id, role, granted_by) values (uid, r, inv.invited_by)
    on conflict do nothing;
  end loop;
  if inv.team_id is not null then
    insert into public.team_members (team_id, user_id, added_by) values (inv.team_id, uid, inv.invited_by)
    on conflict do nothing;
  end if;
  update public.invitations set accepted_at = now() where id = inv.id;
  return true;
end;
$$;

-- One-time setup, run in the SQL editor: makes an existing auth user the
-- first owner. Refuses once any owner exists. Not callable through the API.
create or replace function public.bootstrap_owner(p_email text, p_full_name text)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  uid uuid;
begin
  if exists (select 1 from public.admin_roles where role = 'owner') then
    raise exception 'an owner already exists; invite admins from the admin panel';
  end if;
  select id into uid from auth.users where lower(email) = lower(p_email);
  if uid is null then
    raise exception 'no auth user with email % (invite them in Authentication → Users first)', p_email;
  end if;
  insert into public.admin_profiles (user_id, email, full_name) values (uid, p_email, p_full_name);
  insert into public.admin_roles (user_id, role) values (uid, 'owner');
  return uid;
end;
$$;

revoke execute on function public.bootstrap_owner(text, text) from public, anon, authenticated;
revoke execute on function public.write_audit(text, text, text, jsonb, jsonb, jsonb, uuid) from public, anon, authenticated;
revoke execute on function public.accept_invitation() from public, anon;
revoke execute on function public.log_admin_event(text, jsonb) from public, anon;
grant execute on function public.accept_invitation() to authenticated;
grant execute on function public.log_admin_event(text, jsonb) to authenticated;

-- =========================================================================
-- 7. Row-level security
-- =========================================================================

alter table public.admin_profiles   enable row level security;
alter table public.admin_roles      enable row level security;
alter table public.teams            enable row level security;
alter table public.team_members     enable row level security;
alter table public.invitations      enable row level security;
alter table public.content_versions enable row level security;
alter table public.audit_log        enable row level security;

-- Nothing here is for anonymous users, except published versions below.
revoke all on public.admin_profiles, public.admin_roles, public.teams, public.team_members,
              public.invitations, public.audit_log from anon;
revoke update, delete, truncate on public.audit_log from authenticated, service_role;
revoke insert on public.audit_log from authenticated;
revoke delete, truncate on public.content_versions from anon, authenticated;
revoke insert, update on public.content_versions from anon;

-- Admin accounts: every admin can see the team; only owners change it.
create policy "admins read profiles" on public.admin_profiles
  for select to authenticated using (public.is_admin());
create policy "owners update profiles" on public.admin_profiles
  for update to authenticated using (public.has_role('owner')) with check (public.has_role('owner'));

create policy "admins read roles" on public.admin_roles
  for select to authenticated using (public.is_admin());
create policy "owners grant roles" on public.admin_roles
  for insert to authenticated with check (public.has_role('owner') and granted_by = auth.uid());
create policy "owners revoke roles" on public.admin_roles
  for delete to authenticated using (public.has_role('owner'));

create policy "admins read teams" on public.teams
  for select to authenticated using (public.is_admin());
create policy "owners create teams" on public.teams
  for insert to authenticated with check (public.has_role('owner') and created_by = auth.uid());
create policy "owners update teams" on public.teams
  for update to authenticated using (public.has_role('owner')) with check (public.has_role('owner'));
create policy "owners delete teams" on public.teams
  for delete to authenticated using (public.has_role('owner'));

create policy "admins read team members" on public.team_members
  for select to authenticated using (public.is_admin());
create policy "owners add team members" on public.team_members
  for insert to authenticated with check (public.has_role('owner') and added_by = auth.uid());
create policy "owners update team members" on public.team_members
  for update to authenticated using (public.has_role('owner')) with check (public.has_role('owner'));
create policy "owners remove team members" on public.team_members
  for delete to authenticated using (public.has_role('owner'));

create policy "owners read invitations" on public.invitations
  for select to authenticated using (public.has_role('owner'));
create policy "owners create invitations" on public.invitations
  for insert to authenticated
  with check (public.has_role('owner') and invited_by = auth.uid() and accepted_at is null and revoked_at is null);
create policy "owners revoke invitations" on public.invitations
  for update to authenticated using (public.has_role('owner') and accepted_at is null)
  with check (public.has_role('owner'));

-- Content versions: transitions are checked by content_versions_guard.
create policy "public reads published versions" on public.content_versions
  for select to anon, authenticated using (status = 'published');
create policy "admins read all versions" on public.content_versions
  for select to authenticated using (public.is_admin());
create policy "editors create drafts" on public.content_versions
  for insert to authenticated with check (public.has_role('editor'));
create policy "content roles update versions" on public.content_versions
  for update to authenticated
  using (public.has_role('editor') or public.has_role('scholar') or public.has_role('publisher'))
  with check (public.has_role('editor') or public.has_role('scholar') or public.has_role('publisher'));

-- Audit log: read-only for admins; rows are written only by triggers/functions.
create policy "admins read audit log" on public.audit_log
  for select to authenticated using (public.is_admin());

-- =========================================================================
-- 8. Storage: public, read-only bucket for content packs
-- =========================================================================

insert into storage.buckets (id, name, public)
values ('content', 'content', true)
on conflict (id) do nothing;

create policy "publishers upload content" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'content' and public.has_role('publisher'));
create policy "publishers replace content" on storage.objects
  for update to authenticated
  using (bucket_id = 'content' and public.has_role('publisher'))
  with check (bucket_id = 'content' and public.has_role('publisher'));
create policy "publishers delete content" on storage.objects
  for delete to authenticated
  using (bucket_id = 'content' and public.has_role('publisher'));
