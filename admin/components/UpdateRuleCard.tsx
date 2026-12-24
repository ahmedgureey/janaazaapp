'use client'
import { useActionState, useState } from 'react'
import { saveUpdateRule, type RuleFormState } from '@/app/actions'

type Rule = { minBuild: number; latestBuild: number; force: boolean; storeUrl: string; title: string; message: string }
type Props = { platform: 'android' | 'ios'; label: string; rule: Rule; updatedText: string }

const DEFAULT_TITLE = 'Update Hage Janaazo'
const DEFAULT_MESSAGE = 'A new version of Hage Janaazo is ready. Update now to keep using the app.'

export function UpdateRuleCard({ platform, label, rule, updatedText }: Props) {
  const [state, action, pending] = useActionState<RuleFormState, FormData>(saveUpdateRule, { errors: [] })
  const [dirty, setDirty] = useState(false)
  const [force, setForce] = useState(rule.force)
  const v = state.values ?? {
    minBuild: String(rule.minBuild),
    latestBuild: String(rule.latestBuild),
    force: rule.force,
    storeUrl: rule.storeUrl,
    title: rule.title,
    message: rule.message,
  }

  return (
    <form
      key={`${state.saved ?? 0}-${state.errors.length}`}
      action={action}
      onInput={() => setDirty(true)}
      onReset={() => { setDirty(false); setForce(v.force) }}
      onSubmit={() => setDirty(false)}
      className="card space-y-5 rounded-2xl p-6"
    >
      <input type="hidden" name="platform" value={platform} />
      <div className="flex items-center gap-3">
        <span aria-hidden className="flex h-11 w-11 items-center justify-center rounded-xl bg-brand-100 text-brand-700">
          {platform === 'android' ? (
            <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.8"><rect x="6" y="2.5" width="12" height="19" rx="2.5" /><path d="M11 18.5h2" /></svg>
          ) : (
            <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.8"><path d="M15.5 4.5c-.8 1-2 1.6-3 1.5-.1-1 .4-2.1 1.1-2.8.8-.8 2-1.3 2.9-1.3.1 1-.3 2-1 2.6Z" /><path d="M17.8 12.6c0-2 1.6-3 1.7-3-1-1.4-2.4-1.6-2.9-1.6-1.2-.1-2.4.7-3 .7s-1.6-.7-2.6-.7C9.6 8 8.2 8.8 7.5 10.1c-1.6 2.7-.4 6.8 1.1 9 .8 1.1 1.6 2.3 2.7 2.2 1.1 0 1.5-.7 2.8-.7s1.7.7 2.8.7c1.2 0 1.9-1.1 2.6-2.2.8-1.2 1.2-2.4 1.2-2.5 0 0-2.9-1.1-2.9-4Z" /></svg>
          )}
        </span>
        <div>
          <h2 className="text-lg font-semibold">{label}</h2>
          <p className="text-sm text-ink-muted">{updatedText}</p>
        </div>
      </div>

      <div className="grid gap-3 sm:grid-cols-2">
        <Tile label="Latest build" value={String(rule.latestBuild)} hint="Newest build in the store" />
        {rule.force ? (
          <Tile label="Force update" value="On" hint={`Builds below ${rule.latestBuild} must update`} strong />
        ) : (
          <Tile label="Force update" value="Off" hint={rule.minBuild > 1 ? `Builds below ${rule.minBuild} must update; ${rule.minBuild}–${rule.latestBuild - 1} get a card` : `Builds below ${rule.latestBuild} get a card they can close`} />
        )}
      </div>

      {rule.storeUrl ? (
        <a href={rule.storeUrl} target="_blank" rel="noreferrer noopener" className="inline-flex max-w-full items-center gap-1.5 truncate text-sm font-medium text-brand-700 hover:underline">
          <span className="truncate">{rule.storeUrl}</span>
          <svg aria-hidden viewBox="0 0 24 24" className="h-4 w-4 shrink-0" fill="none" stroke="currentColor" strokeWidth="2"><path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5" /></svg>
        </a>
      ) : (
        <p className="text-sm text-ink-muted">No store link yet: the app does not check for {label} updates.</p>
      )}

      <Field label="Latest build" help="The newest build that is live in the store (the +N of the version, e.g. 1.0.2+4 → 4).">
        <input name="latestBuild" type="number" min={1} required defaultValue={v.latestBuild} className="input sm:max-w-xs" />
      </Field>

      <label className={`flex cursor-pointer items-start gap-3 rounded-xl border p-4 ${force ? 'border-red-300 bg-red-50' : 'border-black/10'}`}>
        <input
          type="checkbox"
          name="force"
          role="switch"
          checked={force}
          onChange={(e) => setForce(e.target.checked)}
          className="peer sr-only"
        />
        <span aria-hidden className={`mt-0.5 flex h-6 w-11 shrink-0 items-center rounded-full p-0.5 transition peer-focus-visible:ring-2 peer-focus-visible:ring-brand-300 ${force ? 'bg-red-600' : 'bg-black/20'}`}>
          <span className={`h-5 w-5 rounded-full bg-white shadow transition ${force ? 'translate-x-5' : ''}`} />
        </span>
        <span className="text-sm">
          <span className="block font-semibold">Force update</span>
          <span className="mt-0.5 block text-ink-muted">
            {force
              ? 'On: everyone on an older build sees a full-screen update page and cannot go back or use the app until they update.'
              : 'Off: older builds get a card they can close.'}
          </span>
          <span className="mt-1 block text-xs text-ink-muted">Turn it on only after the latest build is live in the store, or people are stuck.</span>
        </span>
      </label>

      <details className="rounded-xl border border-black/10 p-4 text-sm" open={!force && Number(v.minBuild) > 1}>
        <summary className="cursor-pointer font-semibold">Advanced: minimum build</summary>
        <div className="mt-3">
          <Field label="Minimum build" help={force ? 'Not used while Force update is on.' : 'Builds below this must update even with Force update off. 1 = nobody.'}>
            <input name="minBuild" type="number" min={1} required defaultValue={v.minBuild} disabled={force} className="input sm:max-w-xs disabled:opacity-50" />
          </Field>
          {force && <input type="hidden" name="minBuild" value={v.minBuild} />}
        </div>
      </details>

      <Field label="Store link" help="Where the Update button sends people. https only.">
        <input name="storeUrl" type="url" placeholder="https://…" defaultValue={v.storeUrl} className="input" />
      </Field>
      <Field label="Update title" help={`Leave empty for “${DEFAULT_TITLE}”.`}>
        <input name="title" maxLength={80} placeholder={DEFAULT_TITLE} defaultValue={v.title} className="input" />
      </Field>
      <Field label="Update message" help="Your own words for users. Leave empty for the app's default text (shown in Somali, Arabic or English).">
        <textarea name="message" rows={3} maxLength={400} placeholder={DEFAULT_MESSAGE} defaultValue={v.message} className="input" />
      </Field>

      {state.errors.length > 0 && (
        <ul role="alert" className="space-y-1 rounded-lg bg-red-50 px-3 py-2 text-sm text-red-700">
          {state.errors.map((e) => <li key={e}>{e}</li>)}
        </ul>
      )}
      {state.saved && !dirty && state.errors.length === 0 ? (
        <p role="status" className="text-sm text-brand-700">Saved. The app sees it within 5 minutes.</p>
      ) : null}

      <div className="flex justify-end gap-2">
        <button type="reset" disabled={!dirty || pending} className="rounded-lg px-4 py-2 text-sm text-ink-muted hover:bg-brand-50 disabled:opacity-40">Reset</button>
        <button type="submit" disabled={(!dirty && state.errors.length === 0) || pending} className="btn">{pending ? 'Saving…' : 'Save'}</button>
      </div>
    </form>
  )
}

function Tile({ label, value, hint, strong }: { label: string; value: string; hint: string; strong?: boolean }) {
  return (
    <div className={`rounded-xl p-4 ${strong ? 'bg-red-50' : 'bg-black/[0.04]'}`}>
      <div className="text-sm text-ink-muted">{label}</div>
      <div className={`mt-1 text-3xl font-bold ${strong ? 'text-red-700' : 'text-ink'}`}>{value}</div>
      <div className="mt-1 text-xs text-ink-muted">{hint}</div>
    </div>
  )
}

function Field({ label, help, children }: { label: string; help: string; children: React.ReactNode }) {
  return (
    <label className="block text-sm">
      <span className="mb-1.5 block font-semibold">{label}</span>
      {children}
      <span className="mt-1.5 block text-xs text-ink-muted">{help}</span>
    </label>
  )
}
