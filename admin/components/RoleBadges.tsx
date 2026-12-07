import { ROLE_LABELS, type Role } from '@/lib/roles'

export function RoleBadges({ roles }: { roles: Role[] }) {
  if (roles.length === 0) return <span className="text-xs text-ink-muted">No roles</span>
  return (
    <span className="flex flex-wrap gap-1">
      {roles.map((r) => (
        <span key={r} className="rounded-full bg-brand-100 px-2 py-0.5 text-xs font-medium text-brand-900">{ROLE_LABELS[r]}</span>
      ))}
    </span>
  )
}
