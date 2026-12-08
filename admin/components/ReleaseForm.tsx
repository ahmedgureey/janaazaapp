'use client'
import Link from 'next/link'
import { useActionState } from 'react'
import { saveRelease, type FormState } from '@/app/actions'

type Option = { value: string; label: string }
export type ReleaseFormValues = {
  id?: string
  platform: string
  versionName: string
  buildNumber: number | ''
  track: string
  status: string
  rolloutPercent: number | null
  releaseDate: string | null
  contentVersion: string
  bundleFile: string
  notes: { so: string; ar: string; en: string }
  internalNotes: string
}

export function ReleaseForm({
  values: initial, platforms, tracks, statuses,
}: { values: ReleaseFormValues; platforms: Option[]; tracks: Option[]; statuses: Option[] }) {
  const [state, action, pending] = useActionState<FormState, FormData>(saveRelease, { errors: [] })
  const v: ReleaseFormValues = state.values ? { ...state.values, buildNumber: Number.isFinite(state.values.buildNumber) ? state.values.buildNumber : '' } : initial

  return (
    <form action={action} className="space-y-6" key={state.attempt ?? 0}>
      {v.id && <input type="hidden" name="id" value={v.id} />}

      {state.errors.length > 0 && (
        <ul role="alert" className="space-y-1 rounded-lg bg-red-50 px-4 py-3 text-sm text-red-700">
          {state.errors.map((e) => <li key={e}>{e}</li>)}
        </ul>
      )}

      <section className="card grid gap-4 sm:grid-cols-3">
        <Select name="platform" label="Platform" options={platforms} defaultValue={v.platform} />
        <Field name="versionName" label="Version" placeholder="1.0.1" defaultValue={v.versionName} required />
        <Field name="buildNumber" label="Build number" type="number" min={1} defaultValue={v.buildNumber} required
          hint="Android versionCode. Must be higher than every earlier build." />
        <Select name="track" label="Track" options={tracks} defaultValue={v.track} />
        <Select name="status" label="Status" options={statuses} defaultValue={v.status} />
        <Field name="rolloutPercent" label="Staged rollout %" type="number" min={0.01} max={100} step="any"
          defaultValue={v.rolloutPercent ?? ''} hint="Production only. Leave empty for 100 %." />
        <Field name="releaseDate" label="Release date" type="date" defaultValue={v.releaseDate ?? ''} />
        <Field name="contentVersion" label="Bundled content version" placeholder="2026.11.28-4" defaultValue={v.contentVersion} />
        <Field name="bundleFile" label="Bundle file" placeholder="releases/hage-janaazo-1.0.1-3.aab" defaultValue={v.bundleFile} />
      </section>

      <section className="card space-y-4">
        <div>
          <h2 className="font-semibold">What’s new (store release notes)</h2>
          <p className="text-xs text-ink-muted">Google Play allows up to 500 characters per language.</p>
        </div>
        <TextArea name="notes_so" label="Somali" defaultValue={v.notes.so} maxLength={500} />
        <TextArea name="notes_ar" label="Arabic" defaultValue={v.notes.ar} maxLength={500} dir="rtl" />
        <TextArea name="notes_en" label="English" defaultValue={v.notes.en} maxLength={500} />
      </section>

      <section className="card">
        <TextArea name="internalNotes" label="Internal notes (not shown to users)" defaultValue={v.internalNotes} maxLength={4000} />
      </section>

      <div className="flex gap-3">
        <button type="submit" disabled={pending} className="btn">{pending ? 'Saving…' : 'Save release'}</button>
        <Link href="/" className="btn-ghost">Cancel</Link>
      </div>
    </form>
  )
}

function Field({ name, label, hint, ...rest }: { name: string; label: string; hint?: string } & React.InputHTMLAttributes<HTMLInputElement>) {
  return (
    <label className="block text-sm">
      <span className="mb-1 block font-medium">{label}</span>
      <input name={name} className="input" {...rest} />
      {hint && <span className="mt-1 block text-xs text-ink-muted">{hint}</span>}
    </label>
  )
}

function Select({ name, label, options, defaultValue }: { name: string; label: string; options: Option[]; defaultValue: string }) {
  return (
    <label className="block text-sm">
      <span className="mb-1 block font-medium">{label}</span>
      <select name={name} defaultValue={defaultValue} className="input">
        {options.map((o) => <option key={o.value} value={o.value}>{o.label}</option>)}
      </select>
    </label>
  )
}

function TextArea({ name, label, ...rest }: { name: string; label: string } & React.TextareaHTMLAttributes<HTMLTextAreaElement>) {
  return (
    <label className="block text-sm">
      <span className="mb-1 block font-medium">{label}</span>
      <textarea name={name} rows={3} className="input" {...rest} />
    </label>
  )
}
