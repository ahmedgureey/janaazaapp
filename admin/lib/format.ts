export function formatDate(value: string | null | undefined) {
  if (!value) return '—'
  const d = value.length === 10 ? new Date(`${value}T00:00:00Z`) : new Date(value)
  return new Intl.DateTimeFormat('en-GB', { dateStyle: 'medium', timeZone: 'UTC' }).format(d)
}

export function formatDateTime(value: string) {
  return new Intl.DateTimeFormat('en-GB', { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(value))
}
