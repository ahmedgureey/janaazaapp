import 'server-only'
import { cache } from 'react'
import { redirect } from 'next/navigation'
import { createClient } from './supabase/server'
import type { Role } from './roles'

export type AdminContext = {
  userId: string
  email: string
  fullName: string
  roles: Role[]
}

/**
 * Every admin page calls this. Order matters:
 *  1. signed in?                         → else /login
 *  2. invited / already an admin?        → else /no-access (accept_invitation works at aal1)
 *  3. MFA enrolled and used this session? → else /mfa/enroll or /mfa/verify
 *  4. profile active? (RLS hides it otherwise) → else /no-access?reason=disabled
 * The database enforces the same rules (RLS requires aal2), so this is UX, not the only guard.
 */
export const requireAdmin = cache(async (): Promise<AdminContext> => {
  const supabase = await createClient()

  const { data: claimsData } = await supabase.auth.getClaims()
  const userId = claimsData?.claims?.sub
  if (!userId) redirect('/login')

  const { data: accepted, error: acceptError } = await supabase.rpc('accept_invitation')
  if (acceptError || accepted !== true) redirect('/no-access')

  const { data: aal } = await supabase.auth.mfa.getAuthenticatorAssuranceLevel()
  if (aal?.nextLevel !== 'aal2') redirect('/mfa/enroll')
  if (aal.currentLevel !== 'aal2') redirect('/mfa/verify')

  const [{ data: profile }, { data: roleRows }] = await Promise.all([
    supabase.from('admin_profiles').select('email, full_name, status').eq('user_id', userId).maybeSingle(),
    supabase.from('admin_roles').select('role').eq('user_id', userId),
  ])
  if (!profile || profile.status !== 'active') redirect('/no-access?reason=disabled')

  return {
    userId,
    email: profile.email,
    fullName: profile.full_name,
    roles: (roleRows ?? []).map((r) => r.role as Role),
  }
})

export function hasRole(ctx: AdminContext, role: Role) {
  return ctx.roles.includes(role)
}
