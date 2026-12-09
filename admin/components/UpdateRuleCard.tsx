'use client'
import { useActionState, useState } from 'react'
import { saveUpdateRule, type RuleFormState } from '@/app/actions'

type Props = {
  platform: 'android' | 'ios'
  label: string
  minBuild: number
  latestBuild: number
  storeUrl: string
  updatedText: string
  liveBuild: number
}

export function UpdateRuleCard(p: Props) {
  const [state, action, pending] = useActionState<RuleFormState, FormData>(saveUpdateRule, { errors: [] })
  const [dirty, setDirty] = useState(false)
  const v = state.values ?? { minBuild: String(p.minBuild), latestBuild: String(p.latestBuild), storeUrl: p.storeUrl }

  return (
    <form
      key={`${state.saved ?? 0}-${state.errors.length}`}
      action={action}
      onInput={() => setDirty(true)}
      onReset={() => setDirty(false)}
      onSubmit={() => setDirty(false)}
      className="card space-y-4"
    >
      <input type="hidden" name="platform" value={p.platform} />
      <div className="flex items-center gap-3">
        <span aria-hidden className="flex h-9 w-9 items-center justify-center rounded-lg bg-brand-50 text-brand-700">
          {p.platform === 'android' ? (
            <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.8"><rect x="6" y="2.5" width="12" height="19" rx="2.5" /><path d="M11 18.5h2" /></svg>
          ) : (
            <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.8"><path d="M15.5 4.5c-.8 1-2 1.6-3 1.5-.1-1 .4-2.1 1.1-2.8.8-.8 2-1.3 2.9-1.3.1 1-.3 2-1 2.6Z" /><path d="M17.8 12.6c0-2 1.6-3 1.7-3-1-1.4-2.4-1.6-2.9-1.6-1.2-.1-2.4.7-3 .7s-1.6-.7-2.6-.7C9.6 8 8.2 8.8 7.5 10.1c-1.6 2.7-.4 6.8 1.1 9 .8 1.1 1.6 2.3 2.7 2.2 1.1 0 1.5-.7 2.8-.7s1.7.7 2.8.7c1.2 0 1.9-1.1 2.6-2.2.8-1.2 1.2-2.4 1.2-2.5 0 0-2.9-1.1-2.9-4Z" /></svg>
          )}
        </span>
        <div>
          <h3 className="font-semibold">{p.label}</h3>
          <p className="text-xs text-ink-muted">{p.updatedText}</p>
        </div>
      </div>

      <div className="grid grid-cols-2 gap-3">
        <Tile label="Minimum build" value={p.minBuild} hint={p.minBuild > 1 ? 'Older builds must update' : 'Nobody is forced'} />
        <Tile label="Latest build" value={p.latestBuild} hint={p.liveBuild ? `Live in store: ${p.liveBuild}` : 'No live build recorded'} />
      </div>

      {p.storeUrl ? (
        <a href={p.storeUrl} target="_blank" rel="noreferrer noopener" className="block truncate text-sm text-brand-700 underline">{p.storeUrl} ↗</a>
      ) : (
        <p className="text-sm text-ink-muted">No store link yet: the app will not check for {p.label} updates.</p>
      )}

      <div className="grid grid-cols-2 gap-3">
        <label className="block text-sm">
          <span className="mb-1 block font-medium">Minimum build</span>
          <input name="minBuild" type="number" min={1} required defaultValue={v.minBuild} className="input" />
        </label>
        <label className="block text-sm">
          <span className="mb-1 block font-medium">Latest build</span>
          <input name="latestBuild" type="number" min={1} required defaultValue={v.latestBuild} className="input" />
        </label>
      </div>
      <label className="block text-sm">
        <span className="mb-1 block font-medium">Store link</span>
        <input name="storeUrl" type="url" placeholder="https://…" defaultValue={v.storeUrl} className="input" />
        <span className="mt-1 block text-xs text-ink-muted">Where the update screen sends people. https only.</span>
      </label>

      {state.errors.length > 0 && (
        <ul role="alert" className="space-y-1 rounded-lg bg-red-50 px-3 py-2 text-sm text-red-700">
          {state.errors.map((e) => <li key={e}>{e}</li>)}
        </ul>
      )}
      {state.saved && !dirty && state.errors.length === 0 ? <p role="status" className="text-sm text-brand-700">Saved. The app sees it within 5 minutes.</p> : null}

      <div className="flex justify-end gap-2">
        <button type="reset" disabled={!dirty || pending} className="rounded-lg px-4 py-2 text-sm text-ink-muted hover:bg-brand-50 disabled:opacity-40">Reset</button>
        <button type="submit" disabled={(!dirty && state.errors.length === 0) || pending} className="btn">{pending ? 'Saving…' : 'Save'}</button>
      </div>
    </form>
  )
}

function Tile({ label, value, hint }: { label: string; value: number; hint: string }) {
  return (
    <div className="rounded-lg bg-brand-50 p-3">
      <div className="text-xs font-medium text-ink-muted">{label}</div>
      <div className="text-2xl font-semibold text-brand-900">{value}</div>
      <div className="text-[11px] text-ink-muted">{hint}</div>
    </div>
  )
}
