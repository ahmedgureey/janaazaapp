import { NextResponse, type NextRequest } from 'next/server'
import type { EmailOtpType } from '@supabase/supabase-js'
import { createClient } from '@/lib/supabase/server'

// Target of the invitation and password-reset emails. Configure the Supabase
// email templates to link to:
//   {{ .SiteURL }}/auth/confirm?token_hash={{ .TokenHash }}&type=invite   (Invite user)
//   {{ .SiteURL }}/auth/confirm?token_hash={{ .TokenHash }}&type=recovery (Reset password)
const ALLOWED: EmailOtpType[] = ['invite', 'recovery']

export async function GET(request: NextRequest) {
  const { searchParams } = request.nextUrl
  const tokenHash = searchParams.get('token_hash')
  const type = searchParams.get('type') as EmailOtpType | null
  const target = request.nextUrl.clone()
  target.search = ''

  if (tokenHash && type && ALLOWED.includes(type)) {
    const supabase = await createClient()
    const { error } = await supabase.auth.verifyOtp({ type, token_hash: tokenHash })
    if (!error) {
      target.pathname = '/set-password'
      return NextResponse.redirect(target)
    }
  }
  target.pathname = '/login'
  target.searchParams.set('error', 'link')
  return NextResponse.redirect(target)
}
