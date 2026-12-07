'use client'
import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { createClient } from '@/lib/supabase/client'
import { AuthCard, FormError } from '@/components/AuthCard'

export default function LoginPage() {
  const router = useRouter()
  const [error, setError] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)

  async function onSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault()
    setBusy(true)
    setError(null)
    const form = new FormData(e.currentTarget)
    const { error } = await createClient().auth.signInWithPassword({
      email: String(form.get('email')),
      password: String(form.get('password')),
    })
    setBusy(false)
    if (error) {
      setError(error.status === 400 ? 'Email or password is incorrect.' : 'Could not reach the sign-in service. Try again.')
      return
    }
    router.replace('/')
    router.refresh()
  }

  return (
    <AuthCard title="Sign in" subtitle="Access is by invitation only.">
      <form onSubmit={onSubmit} className="space-y-4">
        <label className="block text-sm">
          <span className="mb-1 block font-medium">Email</span>
          <input name="email" type="email" autoComplete="email" required className="input" />
        </label>
        <label className="block text-sm">
          <span className="mb-1 block font-medium">Password</span>
          <input name="password" type="password" autoComplete="current-password" required className="input" />
        </label>
        <FormError message={error} />
        <button type="submit" disabled={busy} className="btn w-full">{busy ? 'Signing in…' : 'Sign in'}</button>
      </form>
    </AuthCard>
  )
}
