import { requireAdmin } from '@/lib/auth'
import { createClient } from '@/lib/supabase/server'
import { RoleBadges } from '@/components/RoleBadges'
import { ROLE_DESCRIPTIONS } from '@/lib/roles'
import { formatDateTime } from '@/lib/format'

export default async function AccountPage() {
  const admin = await requireAdmin()
  const supabase = await createClient()
  const [{ data: profile }, { data: teams }, { data: factors }] = await Promise.all([
    supabase.from('admin_profiles').select('created_at, last_sign_in_at').eq('user_id', admin.userId).single(),
    supabase.from('team_members').select('is_lead, teams(name)').eq('user_id', admin.userId),
    supabase.auth.mfa.listFactors(),
  ])

  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-semibold">My account</h1>

      <section className="card grid gap-4 sm:grid-cols-2">
        <Field label="Name" value={admin.fullName || '—'} />
        <Field label="Email" value={admin.email} />
        <Field label="Admin since" value={formatDateTime(profile?.created_at)} />
        <Field label="Last sign-in" value={formatDateTime(profile?.last_sign_in_at)} />
      </section>

      <section className="card">
        <h2 className="font-semibold">Roles</h2>
        <div className="mt-2"><RoleBadges roles={admin.roles} /></div>
        <ul className="mt-3 space-y-1 text-sm text-ink-muted">
          {admin.roles.map((r) => <li key={r}>{ROLE_DESCRIPTIONS[r]}</li>)}
        </ul>
        <p className="mt-3 text-xs text-ink-muted">Only an owner can change roles.</p>
      </section>

      <section className="card">
        <h2 className="font-semibold">Teams</h2>
        {teams && teams.length > 0 ? (
          <ul className="mt-2 text-sm">
            {teams.map((t, i) => {
              const team = t.teams as unknown as { name: string } | null
              return <li key={i}>{team?.name ?? '—'}{t.is_lead ? ' (lead)' : ''}</li>
            })}
          </ul>
        ) : <p className="mt-2 text-sm text-ink-muted">Not in a team yet.</p>}
      </section>

      <section className="card">
        <h2 className="font-semibold">Two-step sign-in</h2>
        <ul className="mt-2 text-sm">
          {(factors?.totp ?? []).filter((f) => f.status === 'verified').map((f) => (
            <li key={f.id}>{f.friendly_name ?? 'Authenticator app'} — added {formatDateTime(f.created_at)}</li>
          ))}
        </ul>
        <p className="mt-2 text-xs text-ink-muted">To replace a lost phone, ask an owner to reset your two-step sign-in.</p>
      </section>
    </div>
  )
}

function Field({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <div className="text-xs font-medium uppercase tracking-wide text-ink-muted">{label}</div>
      <div className="mt-0.5 text-sm">{value}</div>
    </div>
  )
}
