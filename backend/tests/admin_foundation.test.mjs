// Runs the admin migration on PGlite with a minimal Supabase stub, then
// checks RLS, MFA, role separation, owner guards and the audit log.
import { PGlite } from '@electric-sql/pglite';
import { readFileSync } from 'node:fs';

const migration = readFileSync(process.argv[2], 'utf8');
const db = new PGlite();

await db.exec(`
create role anon nologin; create role authenticated nologin; create role service_role nologin bypassrls;
create schema auth; create schema storage;
grant usage on schema auth, storage, public to anon, authenticated, service_role;
create type auth.factor_type as enum ('totp','webauthn','phone');
create type auth.factor_status as enum ('unverified','verified');
create table auth.users (id uuid primary key, email text, email_confirmed_at timestamptz, last_sign_in_at timestamptz);
create table auth.mfa_factors (id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id),
  factor_type auth.factor_type not null default 'totp', status auth.factor_status not null default 'unverified');
create function auth.jwt() returns jsonb language sql stable as $$
  select coalesce(nullif(current_setting('request.jwt.claims', true), ''), '{}')::jsonb $$;
create function auth.uid() returns uuid language sql stable as $$ select nullif(auth.jwt()->>'sub','')::uuid $$;
create table storage.buckets (id text primary key, name text, public boolean);
create table storage.objects (id uuid primary key default gen_random_uuid(), bucket_id text, name text);
alter table storage.objects enable row level security;
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public grant all on functions to anon, authenticated, service_role;
grant all on storage.objects to authenticated;
`);
await db.exec(migration);

const U = {
  owner:     '00000000-0000-0000-0000-000000000001',
  scholar:   '00000000-0000-0000-0000-000000000002',
  publisher: '00000000-0000-0000-0000-000000000003',
  editor:    '00000000-0000-0000-0000-000000000004',
  invitee:   '00000000-0000-0000-0000-000000000005',
  stranger:  '00000000-0000-0000-0000-000000000006',
  sp:        '00000000-0000-0000-0000-000000000007', // scholar + publisher
};
for (const [k, id] of Object.entries(U)) {
  await db.query(`insert into auth.users values ($1, $2, now(), null)`, [id, `${k}@example.test`]);
}

let pass = 0, fail = 0;
const ok = (name, cond, extra = '') => { cond ? pass++ : fail++; console.log(`${cond ? 'PASS' : 'FAIL'}  ${name} ${extra}`); };

async function as(user, aal, fn) {
  await db.exec('reset role');
  const claims = user ? JSON.stringify({ sub: user, aal, role: 'authenticated' }) : '';
  await db.query(`select set_config('request.jwt.claims', $1, false)`, [claims]);
  await db.query(`select set_config('request.headers', $1, false)`, [JSON.stringify({ 'x-forwarded-for': '203.0.113.9, 10.0.0.1', 'user-agent': 'test-agent' })]);
  await db.exec(user ? 'set role authenticated' : 'set role anon');
  try { return await fn(); } finally { await db.exec('reset role'); await db.query(`select set_config('request.jwt.claims', '', false)`); }
}
async function expectError(name, p, re) {
  try { await p; ok(name, false, '(no error)'); }
  catch (e) { ok(name, !re || re.test(e.message), re && !re.test(e.message) ? `(got: ${e.message})` : ''); }
}
const rows = async (sql, params) => (await db.query(sql, params)).rows;

// --- bootstrap
await expectError('bootstrap_owner not callable by API users',
  as(U.owner, 'aal2', () => db.query(`select public.bootstrap_owner('owner@example.test','Owner')`)), /permission denied/);
await db.query(`select public.bootstrap_owner('owner@example.test','Owner')`);
await expectError('second bootstrap refused', db.query(`select public.bootstrap_owner('editor@example.test','X')`), /already exists/);

// --- MFA required
ok('owner without MFA sees no profiles', (await as(U.owner, 'aal1', () => rows('select * from admin_profiles'))).length === 0);
ok('owner with MFA sees profiles', (await as(U.owner, 'aal2', () => rows('select * from admin_profiles'))).length === 1);
ok('anon sees no audit log', (await as(null, null, () => rows('select * from audit_log').catch(() => []))).length === 0);

// --- invitations
await as(U.owner, 'aal2', async () => {
  for (const [who, roles, name] of [['scholar', '{scholar}', 'Sheikh A'], ['publisher', '{publisher}', 'Pub B'],
                                    ['editor', '{editor}', 'Ed C'], ['invitee', '{viewer}', 'Viewer D'], ['sp', '{scholar,publisher}', 'Both E']]) {
    await db.query(`insert into invitations (email, full_name, roles, invited_by) values ($1, $2, $3, $4)`,
      [`${who}@example.test`, name, roles, U.owner]);
  }
});
await expectError('non-owner cannot invite',
  as(U.stranger, 'aal2', () => db.query(`insert into invitations (email, roles, invited_by) values ('x@example.test','{owner}',$1)`, [U.stranger])),
  /row-level security/);
await expectError('duplicate open invite refused',
  as(U.owner, 'aal2', () => db.query(`insert into invitations (email, roles, invited_by) values ('SCHOLAR@example.test','{viewer}',$1)`, [U.owner])),
  /duplicate key/);

for (const k of ['scholar', 'publisher', 'editor', 'invitee', 'sp']) {
  const r = await as(U[k], 'aal1', () => rows('select public.accept_invitation() as ok'));
  ok(`${k} accepts invitation`, r[0].ok === true);
}
ok('stranger has no invitation', (await as(U.stranger, 'aal1', () => rows('select public.accept_invitation() as ok')))[0].ok === false);
ok('stranger cannot read admins', (await as(U.stranger, 'aal2', () => rows('select * from admin_profiles'))).length === 0);
ok('viewer reads admins (5+1)', (await as(U.invitee, 'aal2', () => rows('select * from admin_profiles'))).length === 6);

// --- roles
await expectError('non-owner cannot grant roles',
  as(U.editor, 'aal2', () => db.query(`insert into admin_roles (user_id, role, granted_by) values ($1,'owner',$1)`, [U.editor])), /row-level security/);
await expectError('owner cannot remove own owner role',
  as(U.owner, 'aal2', () => db.query(`delete from admin_roles where user_id=$1 and role='owner'`, [U.owner])), /own owner role/);
await expectError('owner cannot disable self',
  as(U.owner, 'aal2', () => db.query(`update admin_profiles set status='disabled' where user_id=$1`, [U.owner])), /own account/);
await expectError('profile email cannot change',
  as(U.owner, 'aal2', () => db.query(`update admin_profiles set email='z@z.zz' where user_id=$1`, [U.editor])), /cannot change/);

// --- content versions
const V = '2026.12.10-1';
await expectError('scholar cannot create version',
  as(U.scholar, 'aal2', () => db.query(`insert into content_versions (version, schema_version) values ($1, 2)`, [V])), /row-level security|only editors/);
await as(U.editor, 'aal2', () => db.query(`insert into content_versions (version, schema_version, manifest) values ($1, 2, '{"a":1}')`, [V]));
await expectError('editor cannot approve',
  as(U.editor, 'aal2', () => db.query(`update content_versions set status='approved' where version=$1`, [V])), /only scholars/);
await expectError('publisher cannot publish a draft',
  as(U.publisher, 'aal2', () => db.query(`update content_versions set status='published' where version=$1`, [V])), /not allowed/);
await expectError('scholar cannot spoof approver id',
  as(U.sp, 'aal2', async () => {
    await db.query(`update content_versions set status='approved', approved_by_id=$2 where version=$1`, [V, U.scholar]);
    const r = await rows('select approved_by_id from content_versions where version=$1', [V]);
    if (r[0].approved_by_id === U.sp) throw new Error('recorded actor');
  }), /recorded actor/);
// sp approved it; sp must not publish it
await expectError('approver cannot publish same version',
  as(U.sp, 'aal2', () => db.query(`update content_versions set status='published' where version=$1`, [V])), /approver cannot also publish/);
await expectError('manifest frozen after approval',
  as(U.editor, 'aal2', () => db.query(`update content_versions set manifest='{"b":2}' where version=$1`, [V])), /frozen/);
await as(U.publisher, 'aal2', () => db.query(`update content_versions set status='published' where version=$1`, [V]));
let v = (await rows('select * from content_versions where version=$1', [V]))[0];
ok('published with approver name + ids', v.status === 'published' && v.approved_by === 'Both E' && v.published_by_id === U.publisher);
ok('anon sees published version', (await as(null, null, () => rows('select version from content_versions'))).length === 1);
await as(U.publisher, 'aal2', () => db.query(`update content_versions set status='withdrawn' where version=$1`, [V]));
await as(U.publisher, 'aal2', () => db.query(`update content_versions set status='published' where version=$1`, [V]));
ok('rollback re-publish works', (await rows('select status from content_versions where version=$1', [V]))[0].status === 'published');
await expectError('published → draft not allowed',
  as(U.scholar, 'aal2', () => db.query(`update content_versions set status='draft' where version=$1`, [V])), /not allowed/);
await expectError('nobody deletes versions',
  as(U.owner, 'aal2', () => db.query(`delete from content_versions where version=$1`, [V])), /permission denied/);
await expectError('publisher without MFA cannot publish',
  (async () => {
    await as(U.editor, 'aal2', () => db.query(`insert into content_versions (version, schema_version) values ('2026.12.11-1', 2)`));
    await as(U.scholar, 'aal2', () => db.query(`update content_versions set status='approved' where version='2026.12.11-1'`));
    const r = await as(U.publisher, 'aal1', () => rows(`update content_versions set status='published' where version='2026.12.11-1' returning *`));
    if (r.length === 0) throw new Error('blocked by RLS');
  })(), /blocked by RLS|only publishers/);

// --- storage
await expectError('editor cannot upload content',
  as(U.editor, 'aal2', () => db.query(`insert into storage.objects (bucket_id, name) values ('content','manifest.json')`)), /row-level security/);
await as(U.publisher, 'aal2', () => db.query(`insert into storage.objects (bucket_id, name) values ('content','manifest.json')`));
ok('publisher uploads content', true);

// --- auth events
await db.query(`update auth.users set last_sign_in_at = now() where id=$1`, [U.editor]);
await db.query(`insert into auth.mfa_factors (user_id) values ($1)`, [U.editor]);
await db.query(`update auth.mfa_factors set status='verified' where user_id=$1`, [U.editor]);
await as(U.editor, 'aal2', () => db.query(`select public.log_admin_event('auth.sign_out')`));
await expectError('unknown custom event refused',
  as(U.editor, 'aal2', () => db.query(`select public.log_admin_event('version.publish')`)), /unknown event/);

// --- audit log
const log = await as(U.invitee, 'aal2', () => rows('select * from audit_log order by id'));
const actions = log.map(r => `${r.entity_type}:${r.action}`);
ok('audit has invitations', actions.filter(a => a === 'invitations:insert').length === 5);
ok('audit has version updates', actions.filter(a => a === 'content_versions:update').length >= 4);
ok('audit has sign-in + mfa + sign-out', ['auth:auth.sign_in', 'auth:auth.mfa_enrolling', 'auth:auth.mfa_enrolled', 'auth:auth.sign_out'].every(a => actions.includes(a)));
ok('sign-in did not add a profile update row', !log.some(r => r.entity_type === 'admin_profiles' && r.action === 'update'));
const pub = log.find(r => r.entity_type === 'content_versions' && r.new_data?.status === 'published');
ok('audit records actor, email, ip, user agent', pub.actor_id === U.publisher && pub.actor_email === 'publisher@example.test' && pub.ip === '203.0.113.9' && pub.user_agent === 'test-agent');
ok('manifest stored as hash, not body', typeof pub.new_data.manifest === 'string' && pub.new_data.manifest.length === 32);
await expectError('admins cannot insert audit rows',
  as(U.owner, 'aal2', () => db.query(`insert into audit_log (action, entity_type) values ('x','y')`)), /permission denied/);
await expectError('admins cannot delete audit rows',
  as(U.owner, 'aal2', () => db.query(`delete from audit_log`)), /permission denied/);
await expectError('even the db owner cannot update audit rows', db.query(`update audit_log set action='x'`), /append-only/);
await expectError('even the db owner cannot truncate audit log', db.query(`truncate audit_log`), /append-only/);

// --- last owner guard (service role / SQL editor)
await expectError('last owner role cannot be removed',
  db.query(`delete from admin_roles where user_id=$1 and role='owner'`, [U.owner]), /active owner must remain/);

console.log(`\n${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
