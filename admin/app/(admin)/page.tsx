import { requireAdmin, hasRole } from '@/lib/auth'
import { createClient } from '@/lib/supabase/server'
import { RoleBadges } from '@/components/RoleBadges'
import { describeAudit, formatDateTime } from '@/lib/format'

const VERSION_STATUSES = ['draft', 'approved', 'published', 'withdrawn'] as const

export default async function DashboardPage() {
  const admin = await requireAdmin()
  const supabase = await createClient()
  const isOwner = hasRole(admin, 'owner')

  const [admins, teams, invites, versions, audit] = await Promise.all([
    supabase.from('admin_profiles').select('status'),
    supabase.from('teams').select('id', { count: 'exact', head: true }),
    isOwner
      ? supabase.from('invitations').select('id', { count: 'exact', head: true })
          .is('accepted_at', null).is('revoked_at', null).gt('expires_at', new Date().toISOString())
      : Promise.resolve({ count: null }),
    supabase.from('content_versions').select('version, status, published_at, approved_by').order('version', { ascending: false }),
    supabase.from('audit_log').select('id, occurred_at, actor_email, action, entity_type, entity_id, new_data')
      .order('occurred_at', { ascending: false }).limit(15),
  ])

  const activeAdmins = (admins.data ?? []).filter((a) => a.status === 'active').length
  const versionRows = versions.data ?? []
  const live = versionRows.find((v) => v.status === 'published')
  const byStatus = Object.fromEntries(VERSION_STATUSES.map((s) => [s, versionRows.filter((v) => v.status === s).length]))

  return (
    <div className="space-y-8">
      <header>
        <h1 className="text-2xl font-semibold">Assalaamu calaykum{admin.fullName ? `, ${admin.fullName}` : ''}</h1>
        <div className="mt-2 flex items-center gap-2 text-sm text-ink-muted">
          Your roles: <RoleBadges roles={admin.roles} />
        </div>
      </header>

      <section className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4" aria-label="Summary">
        <Stat label="Live content version" value={live?.version ?? 'None yet'} hint={live ? `Published ${formatDateTime(live.published_at)}` : 'App uses its bundled content'} />
        <Stat label="Active admins" value={String(activeAdmins)} hint={isOwner && invites.count ? `${invites.count} open invitation(s)` : undefined} />
        <Stat label="Teams" value={String(teams.count ?? 0)} />
        <Stat
          label="Content versions"
          value={String(versionRows.length)}
          hint={VERSION_STATUSES.map((s) => `${byStatus[s]} ${s}`).join(' · ')}
        />
      </section>

      <section className="card">
        <h2 className="font-semibold">Recent activity</h2>
        <p className="text-xs text-ink-muted">From the audit log. Every change and sign-in is recorded and cannot be edited.</p>
        {audit.data && audit.data.length > 0 ? (
          <ul className="mt-4 divide-y divide-black/5">
            {audit.data.map((row) => (
              <li key={row.id} className="flex items-baseline justify-between gap-4 py-2 text-sm">
                <span>
                  <span className="font-medium">{row.actor_email ?? 'System'}</span>{' '}
                  <span className="text-ink-muted">{describeAudit(row.action, row.entity_type, row.entity_id, row.new_data)}</span>
                </span>
                <time className="shrink-0 text-xs text-ink-muted" dateTime={row.occurred_at}>{formatDateTime(row.occurred_at)}</time>
              </li>
            ))}
          </ul>
        ) : (
          <p className="mt-4 text-sm text-ink-muted">No activity yet.</p>
        )}
      </section>
    </div>
  )
}

function Stat({ label, value, hint }: { label: string; value: string; hint?: string }) {
  return (
    <div className="card">
      <div className="text-xs font-medium uppercase tracking-wide text-ink-muted">{label}</div>
      <div className="mt-1 text-2xl font-semibold text-brand-900">{value}</div>
      {hint && <div className="mt-1 text-xs text-ink-muted">{hint}</div>}
    </div>
  )
}
