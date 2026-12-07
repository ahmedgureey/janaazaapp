'use client'
import { useEffect, useState } from 'react'
import { useRouter } from 'next/navigation'
import { createClient } from '@/lib/supabase/client'
import { AuthCard, FormError } from '@/components/AuthCard'

type Enrolment = { factorId: string; qr: string; secret: string }

export default function MfaEnrollPage() {
  const router = useRouter()
  const [enrolment, setEnrolment] = useState<Enrolment | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)

  useEffect(() => {
    let cancelled = false
    ;(async () => {
      const supabase = createClient()
      const { data: factors } = await supabase.auth.mfa.listFactors()
      if (factors?.totp?.some((f) => f.status === 'verified')) {
        router.replace('/mfa/verify')
        return
      }
      // Remove half-finished enrolments from earlier attempts.
      for (const f of factors?.all ?? []) {
        if (f.status !== 'verified') await supabase.auth.mfa.unenroll({ factorId: f.id })
      }
      const { data, error } = await supabase.auth.mfa.enroll({ factorType: 'totp', friendlyName: 'Authenticator app' })
      if (cancelled) return
      if (error || !data) return setError(error?.message ?? 'Could not start two-step setup.')
      setEnrolment({ factorId: data.id, qr: data.totp.qr_code, secret: data.totp.secret })
    })()
    return () => {
      cancelled = true
    }
  }, [router])

  async function onSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault()
    if (!enrolment) return
    setBusy(true)
    setError(null)
    const code = String(new FormData(e.currentTarget).get('code')).replace(/\s/g, '')
    const { error } = await createClient().auth.mfa.challengeAndVerify({ factorId: enrolment.factorId, code })
    setBusy(false)
    if (error) return setError('That code is not valid. Check the time on your phone and try again.')
    router.replace('/')
    router.refresh()
  }

  return (
    <AuthCard title="Set up two-step sign-in" subtitle="Required for every admin. Scan the code with an authenticator app (Google Authenticator, Microsoft Authenticator, 1Password…).">
      {!enrolment && !error && <p className="text-sm text-ink-muted">Preparing…</p>}
      {enrolment && (
        <form onSubmit={onSubmit} className="space-y-4">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src={enrolment.qr} alt="QR code for your authenticator app" className="mx-auto h-44 w-44" />
          <details className="text-xs text-ink-muted">
            <summary className="cursor-pointer">Can’t scan? Enter this key instead</summary>
            <code className="mt-2 block break-all rounded bg-brand-50 p-2">{enrolment.secret}</code>
          </details>
          <label className="block text-sm">
            <span className="mb-1 block font-medium">6-digit code from the app</span>
            <input name="code" inputMode="numeric" autoComplete="one-time-code" pattern="[0-9 ]{6,7}" required className="input tracking-widest" />
          </label>
          <FormError message={error} />
          <button type="submit" disabled={busy} className="btn w-full">{busy ? 'Checking…' : 'Turn on two-step sign-in'}</button>
        </form>
      )}
      {!enrolment && <FormError message={error} />}
    </AuthCard>
  )
}
