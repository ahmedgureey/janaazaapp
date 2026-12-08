import { notFound } from 'next/navigation'
import { ReleaseForm } from '@/components/ReleaseForm'
import { readData, label } from '@/lib/releases'
import { platformOptions, statusOptions, trackOptions } from '@/lib/options'
import { removeRelease } from '@/app/actions'
import { formatDateTime } from '@/lib/format'
import { DeleteButton } from '@/components/DeleteButton'

export const dynamic = 'force-dynamic'

export default async function EditReleasePage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params
  const data = await readData()
  const release = data.releases.find((r) => r.id === id)
  if (!release) notFound()
  const history = data.history.filter((h) => h.releaseId === id)

  return (
    <div className="space-y-6">
      <div className="flex items-start justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold">{label(release)}</h1>
          <p className="text-sm text-ink-muted">Added {formatDateTime(release.createdAt)} · last changed {formatDateTime(release.updatedAt)}</p>
        </div>
        <form action={removeRelease}>
          <input type="hidden" name="id" value={release.id} />
          <DeleteButton what={label(release)} />
        </form>
      </div>

      <ReleaseForm platforms={platformOptions} tracks={trackOptions} statuses={statusOptions} values={release} />

      <section className="card">
        <h2 className="font-semibold">History of this release</h2>
        <ul className="mt-3 divide-y divide-black/5 text-sm">
          {history.map((h, i) => (
            <li key={i} className="py-2">
              <div className="flex justify-between gap-4">
                <span>{h.summary}</span>
                <time dateTime={h.at} className="text-xs text-ink-muted">{formatDateTime(h.at)}</time>
              </div>
              {h.changes && h.action === 'updated' && (
                <ul className="mt-1 space-y-0.5 text-xs text-ink-muted">
                  {Object.entries(h.changes).map(([k, [a, b]]) => (
                    <li key={k}><span className="font-medium">{k}</span>: {JSON.stringify(a)} → {JSON.stringify(b)}</li>
                  ))}
                </ul>
              )}
            </li>
          ))}
        </ul>
      </section>
    </div>
  )
}
