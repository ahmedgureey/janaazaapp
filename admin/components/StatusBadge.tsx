import { STATUS_LABELS, type Status } from '@/lib/releases'

const COLORS: Record<Status, string> = {
  preparing: 'bg-sand-100 text-sand-500',
  uploaded: 'bg-blue-50 text-blue-700',
  in_review: 'bg-amber-50 text-amber-700',
  available: 'bg-brand-100 text-brand-900',
  halted: 'bg-orange-50 text-orange-700',
  rejected: 'bg-red-50 text-red-700',
  replaced: 'bg-black/5 text-ink-muted',
}

export function StatusBadge({ status }: { status: Status }) {
  return <span className={`inline-block rounded-full px-2 py-0.5 text-xs font-medium ${COLORS[status]}`}>{STATUS_LABELS[status]}</span>
}
