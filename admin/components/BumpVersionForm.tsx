'use client'
import { useActionState } from 'react'
import { bumpVersion, type FormState } from '@/app/actions'

export function BumpVersionForm({ current, previews }: { current: string; previews: Record<string, string> }) {
  const [state, action, pending] = useActionState<FormState, FormData>(bumpVersion, { errors: [] })
  return (
    <form
      action={action}
      onSubmit={(e) => {
        const kind = new FormData(e.currentTarget).get('kind') as string
        if (!confirm(`Change the app version from ${current} to ${previews[kind]}?\n\nThis edits pubspec.yaml and lib/core/constants.dart.`)) e.preventDefault()
      }}
      className="space-y-3"
    >
      <div className="grid gap-2 sm:grid-cols-4">
        {(['build', 'patch', 'minor', 'major'] as const).map((kind, i) => (
          <label key={kind} className="flex cursor-pointer items-start gap-2 rounded-lg border border-black/10 p-3 text-sm has-[:checked]:border-brand-500 has-[:checked]:bg-brand-50">
            <input type="radio" name="kind" value={kind} defaultChecked={i === 0} className="mt-1" />
            <span>
              <span className="block font-medium">{kind === 'build' ? 'New build only' : kind[0].toUpperCase() + kind.slice(1)}</span>
              <span className="block font-mono text-xs text-ink-muted">{previews[kind]}</span>
            </span>
          </label>
        ))}
      </div>
      {state.errors.length > 0 && <p role="alert" className="text-sm text-red-700">{state.errors.join(' ')}</p>}
      <button type="submit" disabled={pending} className="btn-ghost">{pending ? 'Updating…' : 'Set next version'}</button>
    </form>
  )
}
