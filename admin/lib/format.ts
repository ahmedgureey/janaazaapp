export function formatDateTime(value: string | null | undefined) {
  if (!value) return '—'
  return new Intl.DateTimeFormat('en-GB', { dateStyle: 'medium', timeStyle: 'short', timeZone: 'Africa/Mogadishu' }).format(new Date(value))
}

const ACTION_LABELS: Record<string, string> = {
  'auth.sign_in': 'Signed in',
  'auth.sign_out': 'Signed out',
  'auth.mfa_enrolling': 'Started two-step setup',
  'auth.mfa_enrolled': 'Turned on two-step sign-in',
  'auth.mfa_removed': 'Removed two-step sign-in',
  'auth.password_changed': 'Changed password',
}

const ENTITY_LABELS: Record<string, string> = {
  admin_profiles: 'admin',
  admin_roles: 'role',
  teams: 'team',
  team_members: 'team member',
  invitations: 'invitation',
  content_versions: 'content version',
}

export function describeAudit(action: string, entityType: string, entityId: string | null, newData: Record<string, unknown> | null) {
  if (ACTION_LABELS[action]) return ACTION_LABELS[action]
  const entity = ENTITY_LABELS[entityType] ?? entityType
  const verb = action === 'insert' ? 'Created' : action === 'delete' ? 'Removed' : 'Updated'
  let detail = ''
  if (entityType === 'content_versions') detail = `${entityId}${newData?.status ? ` → ${newData.status}` : ''}`
  else if (entityType === 'admin_roles' && newData?.role) detail = String(newData.role)
  else if (entityType === 'invitations' && newData?.email) detail = String(newData.email)
  else if (entityType === 'teams' && newData?.name) detail = String(newData.name)
  return `${verb} ${entity}${detail ? `: ${detail}` : ''}`
}
