import { NextResponse, type NextRequest } from 'next/server'
import { SESSION_COOKIE, authEnabled, verifySessionToken } from '@/lib/session'

// Online (Coolify) the admin requires a password; locally without
// ADMIN_PASSWORD it stays open because it only listens on 127.0.0.1.
export async function proxy(request: NextRequest) {
  // Public endpoints: container health check, and the rules the mobile app reads.
  if (request.nextUrl.pathname === '/api/health' || request.nextUrl.pathname === '/api/app-versions') {
    return NextResponse.next()
  }
  if (!authEnabled()) {
    if (process.env.NODE_ENV === 'production' && process.env.ALLOW_NO_PASSWORD !== 'true') {
      return new NextResponse(
        'Hage Janaazo admin: ADMIN_PASSWORD is not set, so the admin stays closed.\n' +
          'In Coolify, add ADMIN_PASSWORD and ADMIN_SESSION_SECRET as runtime environment variables and redeploy.',
        { status: 503, headers: { 'content-type': 'text/plain; charset=utf-8' } },
      )
    }
    return NextResponse.next()
  }
  const path = request.nextUrl.pathname
  if (path === '/login') return NextResponse.next()
  if (await verifySessionToken(request.cookies.get(SESSION_COOKIE)?.value)) return NextResponse.next()

  const login = request.nextUrl.clone()
  login.pathname = '/login'
  login.search = ''
  return NextResponse.redirect(login)
}

export const config = {
  matcher: ['/((?!_next/static|_next/image|favicon.ico).*)'],
}
