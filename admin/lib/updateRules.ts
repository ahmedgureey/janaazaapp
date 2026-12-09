import 'server-only'
import { PLATFORM_LABELS, readData, writeData, type Platform, type Release, type UpdateRule } from './releases'

const PLAY_URL = 'https://play.google.com/store/apps/details?id=com.hage.janaazo'

/** Highest build of this platform that is live in the store ("Available to users"). */
export function highestAvailableBuild(releases: Release[], platform: Platform) {
  return releases
    .filter((r) => r.platform === platform && r.status === 'available')
    .reduce((m, r) => Math.max(m, r.buildNumber), 0)
}

/** Stored rule, or a safe default (minimum build 1 never forces anyone). */
export function ruleFor(rules: Partial<Record<Platform, UpdateRule>>, releases: Release[], platform: Platform): UpdateRule {
  const stored = rules[platform]
  if (stored) return stored
  return {
    minBuild: 1,
    latestBuild: Math.max(1, highestAvailableBuild(releases, platform)),
    storeUrl: platform === 'android' ? PLAY_URL : '',
    updatedAt: null,
  }
}

export function validateRule(platform: Platform, rule: Omit<UpdateRule, 'updatedAt'>, releases: Release[]): string[] {
  const errors: string[] = []
  const name = PLATFORM_LABELS[platform]
  const isInt = (n: number) => Number.isInteger(n) && n >= 1 && n <= 2_100_000_000
  if (!isInt(rule.minBuild)) errors.push(`${name}: minimum build must be a whole number of 1 or more.`)
  if (!isInt(rule.latestBuild)) errors.push(`${name}: latest build must be a whole number of 1 or more.`)
  if (isInt(rule.minBuild) && isInt(rule.latestBuild) && rule.minBuild > rule.latestBuild)
    errors.push(`${name}: minimum build cannot be higher than the latest build.`)
  if (rule.storeUrl) {
    let ok = false
    try {
      const u = new URL(rule.storeUrl)
      ok = u.protocol === 'https:' && rule.storeUrl.length <= 300
    } catch {}
    if (!ok) errors.push(`${name}: store link must be a full https:// address.`)
  } else if (rule.minBuild > 1) {
    errors.push(`${name}: add the store link before forcing an update, or people have nowhere to go.`)
  }
  // Safety: never force people to a build they cannot download yet.
  if (isInt(rule.minBuild) && rule.minBuild > 1) {
    const live = highestAvailableBuild(releases, platform)
    if (rule.minBuild > live) {
      errors.push(
        live === 0
          ? `${name}: no build is marked "Available to users" yet, so the minimum build must stay 1. Mark the live release first.`
          : `${name}: minimum build ${rule.minBuild} is higher than the newest live build (${live}). Users would be stuck on the update screen. Mark the new release "Available to users" first.`,
      )
    }
  }
  return errors
}

export async function saveRule(platform: Platform, input: Omit<UpdateRule, 'updatedAt'>): Promise<string[]> {
  const data = await readData()
  const errors = validateRule(platform, input, data.releases)
  if (errors.length) return errors
  const before = ruleFor(data.updateRules, data.releases, platform)
  const after: UpdateRule = { ...input, updatedAt: new Date().toISOString() }
  const changes: Record<string, [unknown, unknown]> = {}
  for (const k of ['minBuild', 'latestBuild', 'storeUrl'] as const) {
    if (before[k] !== after[k]) changes[k] = [before[k], after[k]]
  }
  if (Object.keys(changes).length === 0) return []
  data.updateRules = { ...data.updateRules, [platform]: after }
  data.history.unshift({
    at: after.updatedAt!,
    action: 'update_rule_changed',
    releaseId: null,
    summary: `${PLATFORM_LABELS[platform]} update rule: minimum build ${after.minBuild}, latest build ${after.latestBuild}`,
    changes,
  })
  await writeData(data)
  return []
}
