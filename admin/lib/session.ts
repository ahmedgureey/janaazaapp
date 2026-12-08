// Signed session cookie for the online admin. Works in proxy and server code
// (Web Crypto only). Sign-in is turned on by setting ADMIN_PASSWORD.

export const SESSION_COOKIE = 'hj_admin_session'
export const SESSION_HOURS = 12

export function authEnabled() {
  return Boolean(process.env.ADMIN_PASSWORD)
}

function secret() {
  const s = process.env.ADMIN_SESSION_SECRET
  if (!s || s.length < 32) throw new Error('ADMIN_SESSION_SECRET must be set (at least 32 characters) when ADMIN_PASSWORD is set.')
  return s
}

async function hmac(data: string) {
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(secret()), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign'])
  const sig = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(data))
  return Array.from(new Uint8Array(sig), (b) => b.toString(16).padStart(2, '0')).join('')
}

function safeEqual(a: string, b: string) {
  if (a.length !== b.length) return false
  let diff = 0
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i)
  return diff === 0
}

export async function createSessionToken() {
  const expires = Date.now() + SESSION_HOURS * 3600_000
  return `${expires}.${await hmac(`session:${expires}`)}`
}

export async function verifySessionToken(token: string | undefined) {
  if (!token) return false
  const [expires, sig] = token.split('.')
  if (!expires || !sig || !/^\d+$/.test(expires) || Number(expires) < Date.now()) return false
  return safeEqual(sig, await hmac(`session:${expires}`))
}

/** Constant-time password check (compares HMACs, so lengths do not leak). */
export async function checkPassword(input: string) {
  const expected = process.env.ADMIN_PASSWORD ?? ''
  if (!expected) return false
  return safeEqual(await hmac(`pw:${input}`), await hmac(`pw:${expected}`))
}
