'use client'
import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { createClient } from '@/lib/supabase/client'
import { AuthCard, FormError } from '@/components/AuthCard'

const MIN_LENGTH = 12

export default function SetPasswordPage() {
  const router = useRouter()
  const [error, setError] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)

  async function onSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = new FormData(e.currentTarget)
    const password = String(form.get('password'))
    if (password.length < MIN_LENGTH) return setError(`Use at least ${MIN_LENGTH} characters.`)
    if (password !== String(form.get('confirm'))) return setError('The two passwords do not match.')
    setBusy(true)
    setError(null)
    const supabase = createClient()
    const { error } = await supabase.auth.updateUser({ password })
    if (error) {
      setBusy(false)
      return setError(error.message)
    }
    // Logged only if the user is already an admin (password reset); ignored otherwise.
    await supabase.rpc('log_admin_event', { p_action: 'auth.password_changed' })
    router.replace('/')
    router.refresh()
  }

  return (
    <AuthCard title="Choose a password" subtitle={`At least ${MIN_LENGTH} characters. Next you will set up two-step sign-in.`}>
      <form onSubmit={onSubmit} className="space-y-4">
        <label className="block text-sm">
          <span className="mb-1 block font-medium">New password</span>
          <input name="password" type="password" autoComplete="new-password" required className="input" />
        </label>
        <label className="block text-sm">
          <span className="mb-1 block font-medium">Repeat password</span>
          <input name="confirm" type="password" autoComplete="new-password" required className="input" />
        </label>
        <FormError message={error} />
        <button type="submit" disabled={busy} className="btn w-full">{busy ? 'Saving…' : 'Save password'}</button>
      </form>
    </AuthCard>
  )
}
