// Runs once when the server starts: report missing online settings in the
// container logs (Coolify → Logs), without printing any values.
export function register() {
  if (process.env.NODE_ENV !== 'production') return
  const problems: string[] = []
  if (!process.env.ADMIN_PASSWORD) problems.push('ADMIN_PASSWORD is not set (the site will answer 503 until it is).')
  if (process.env.ADMIN_PASSWORD && (process.env.ADMIN_SESSION_SECRET ?? '').length < 32)
    problems.push('ADMIN_SESSION_SECRET is missing or shorter than 32 characters (sign-in will fail).')
  if (problems.length) {
    console.warn(`[admin] Configuration problems:\n  - ${problems.join('\n  - ')}\n  Set them as runtime environment variables and redeploy.`)
  } else {
    console.log('[admin] Sign-in is configured.')
  }
}
