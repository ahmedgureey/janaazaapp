'use client'
import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { createClient } from '@/lib/supabase/client'
import { AuthCard, FormError } from '@/components/AuthCard'

export default function MfaVerifyPage() {
  const router = useRouter()
  const [error, setError] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)

  async function onSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault()
    setBusy(true)
    setError(null)
    const code = String(new FormData(e.currentTarget).get('code')).replace(/\s/g, '')
    const supabase = createClient()
    const { data: factors } = await supabase.auth.mfa.listFactors()
    const factor = factors?.totp?.find((f) => f.status === 'verified')
    if (!factor) {
      router.replace('/mfa/enroll')
      return
    }
    const { error } = await supabase.auth.mfa.challengeAndVerify({ factorId: factor.id, code })
    setBusy(false)
    if (error) return setError('That code is not valid. Try the newest code in your app.')
    router.replace('/')
    router.refresh()
  }

  return (
    <AuthCard title="Two-step sign-in" subtitle="Enter the 6-digit code from your authenticator app.">
      <form onSubmit={onSubmit} className="space-y-4">
        <input name="code" inputMode="numeric" autoComplete="one-time-code" pattern="[0-9 ]{6,7}" required autoFocus aria-label="6-digit code" className="input text-center text-lg tracking-[0.4em]" />
        <FormError message={error} />
        <button type="submit" disabled={busy} className="btn w-full">{busy ? 'Checking…' : 'Continue'}</button>
      </form>
      <form action="/auth/signout" method="post" className="mt-3 text-center">
        <button className="text-xs text-ink-muted underline">Sign out</button>
      </form>
    </AuthCard>
  )
}
