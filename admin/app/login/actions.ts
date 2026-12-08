'use server'
import { cookies } from 'next/headers'
import { redirect } from 'next/navigation'
import { SESSION_COOKIE, SESSION_HOURS, checkPassword, createSessionToken } from '@/lib/session'

export async function login(_prev: { error: string | null }, form: FormData) {
  const ok = await checkPassword(String(form.get('password') ?? ''))
  if (!ok) {
    // Slow down guessing.
    await new Promise((r) => setTimeout(r, 1200))
    return { error: 'Wrong password.' }
  }
  const store = await cookies()
  store.set(SESSION_COOKIE, await createSessionToken(), {
    httpOnly: true,
    secure: process.env.NODE_ENV === 'production',
    sameSite: 'lax',
    path: '/',
    maxAge: SESSION_HOURS * 3600,
  })
  redirect('/')
}

export async function logout() {
  const store = await cookies()
  store.delete(SESSION_COOKIE)
  redirect('/login')
}
