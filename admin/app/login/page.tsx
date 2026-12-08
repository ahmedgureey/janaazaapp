'use client'
import { useActionState } from 'react'
import { login } from './actions'

export default function LoginPage() {
  const [state, action, pending] = useActionState(login, { error: null as string | null })
  return (
    <div className="mx-auto mt-16 max-w-sm">
      <form action={action} className="card space-y-4">
        <div>
          <h1 className="text-lg font-semibold">Sign in</h1>
          <p className="text-sm text-ink-muted">Hage Janaazo app versions admin.</p>
        </div>
        <label className="block text-sm">
          <span className="mb-1 block font-medium">Password</span>
          <input name="password" type="password" autoComplete="current-password" required autoFocus className="input" />
        </label>
        {state.error && <p role="alert" className="rounded-lg bg-red-50 px-3 py-2 text-sm text-red-700">{state.error}</p>}
        <button type="submit" disabled={pending} className="btn w-full">{pending ? 'Checking…' : 'Sign in'}</button>
      </form>
    </div>
  )
}
