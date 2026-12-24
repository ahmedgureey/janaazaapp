import { type NextRequest } from 'next/server'
import { PLATFORMS, effectiveMinBuild, getRule, type Platform } from '@/lib/updateRules'

// Public, read-only: the mobile app asks at launch whether its build is too old.
//   GET /api/app-versions?platform=android
//   → { "platform": "android", "min_build": 4, "latest_build": 5, "store_url": "https://…",
//       "title": "", "message": "" }
// With "Force update" on, min_build equals latest_build.
// title/message are empty when the app should use its own text.
// No sign-in, no personal data; the request carries only the platform name.
export const dynamic = 'force-dynamic'

const HEADERS = {
  'cache-control': 'public, max-age=300',
  'access-control-allow-origin': '*',
}

export async function GET(request: NextRequest) {
  const platform = request.nextUrl.searchParams.get('platform') as Platform | null
  if (!platform || !PLATFORMS.includes(platform)) {
    return Response.json({ error: 'platform must be android or ios' }, { status: 400, headers: HEADERS })
  }
  const rule = await getRule(platform)
  if (!rule.storeUrl) {
    return Response.json({ error: 'no update rule for this platform' }, { status: 404, headers: HEADERS })
  }
  return Response.json(
    {
      platform,
      min_build: effectiveMinBuild(rule),
      latest_build: rule.latestBuild,
      store_url: rule.storeUrl,
      title: rule.title,
      message: rule.message,
    },
    { headers: HEADERS },
  )
}
