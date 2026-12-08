// Container health check (Coolify / Docker). Says only that the server runs;
// it does not depend on sign-in settings, so a missing password shows up as a
// clear message on the site and in the logs instead of a failed deployment.
export const dynamic = 'force-dynamic'

export function GET() {
  return Response.json({ ok: true })
}
