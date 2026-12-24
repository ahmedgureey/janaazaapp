import 'server-only'
import { promises as fs } from 'node:fs'
import path from 'node:path'

// The update rules live in one small JSON file. Online, RELEASES_DATA_FILE points at
// a persistent volume (/data/app-releases.json); it is seeded from the bundled copy
// in admin/data/ the first time. (The file name is kept from the earlier version so
// rules already saved on the server stay.)
const BUNDLED_FILE = path.join(/* turbopackIgnore: true */ process.cwd(), 'data', 'app-releases.json')
const DATA_FILE = process.env.RELEASES_DATA_FILE || BUNDLED_FILE

export const PLATFORMS = ['android', 'ios'] as const
export type Platform = (typeof PLATFORMS)[number]
export const PLATFORM_LABELS: Record<Platform, string> = { android: 'Android', ios: 'iOS' }

const PLAY_URL = 'https://play.google.com/store/apps/details?id=com.hage.janaazo'
export const TITLE_MAX = 80
export const MESSAGE_MAX = 400

/** What the app is told at launch (public endpoint /api/app-versions). */
export type UpdateRule = {
  minBuild: number // builds below this must update (full-screen, cannot continue)
  latestBuild: number // newest build in the store
  force: boolean // true: everyone below latestBuild must update (full-screen, no way back)
  storeUrl: string // where the Update button sends people (https only)
  title: string // optional; empty = the app's own text
  message: string // optional; empty = the app's own text (Somali, Arabic or English)
  updatedAt: string | null
}
export type RuleInput = Omit<UpdateRule, 'updatedAt'>

type DataFile = { updateRules?: Partial<Record<Platform, Partial<UpdateRule>>>; [key: string]: unknown }

async function readFile(): Promise<DataFile> {
  try {
    return JSON.parse(await fs.readFile(DATA_FILE, 'utf8')) as DataFile
  } catch (e) {
    if ((e as NodeJS.ErrnoException).code !== 'ENOENT') throw e
    if (DATA_FILE !== BUNDLED_FILE) {
      try {
        const seed = JSON.parse(await fs.readFile(BUNDLED_FILE, 'utf8')) as DataFile
        await writeFile(seed)
        return seed
      } catch {
        // no bundled copy: start empty
      }
    }
    return {}
  }
}

async function writeFile(data: DataFile) {
  await fs.mkdir(path.dirname(DATA_FILE), { recursive: true })
  const tmp = `${DATA_FILE}.${process.pid}.tmp`
  await fs.writeFile(tmp, JSON.stringify(data, null, 2) + '\n', 'utf8')
  await fs.rename(tmp, DATA_FILE)
}

/** The build below which the app must update: everyone below latest when forced. */
export function effectiveMinBuild(rule: Pick<UpdateRule, 'minBuild' | 'latestBuild' | 'force'>) {
  return rule.force ? rule.latestBuild : rule.minBuild
}

/** Stored rule, or a safe default (minimum build 1 never forces anyone). */
export async function getRule(platform: Platform): Promise<UpdateRule> {
  const stored = (await readFile()).updateRules?.[platform] ?? {}
  return {
    minBuild: stored.minBuild ?? 1,
    latestBuild: stored.latestBuild ?? stored.minBuild ?? 1,
    force: stored.force ?? true, // on unless the admin turned it off
    storeUrl: stored.storeUrl ?? (platform === 'android' ? PLAY_URL : ''),
    title: stored.title ?? '',
    message: stored.message ?? '',
    updatedAt: stored.updatedAt ?? null,
  }
}

export function validateRule(rule: RuleInput): string[] {
  const errors: string[] = []
  const isInt = (n: number) => Number.isInteger(n) && n >= 1 && n <= 2_100_000_000
  if (!isInt(rule.minBuild)) errors.push('Minimum build must be a whole number of 1 or more.')
  if (!isInt(rule.latestBuild)) errors.push('Latest build must be a whole number of 1 or more.')
  if (!rule.force && isInt(rule.minBuild) && isInt(rule.latestBuild) && rule.minBuild > rule.latestBuild)
    errors.push('Minimum build cannot be higher than the latest build.')
  if (rule.storeUrl) {
    let ok = false
    try {
      ok = new URL(rule.storeUrl).protocol === 'https:' && rule.storeUrl.length <= 300
    } catch {}
    if (!ok) errors.push('Store link must be a full https:// address.')
  } else if (rule.minBuild > 1 || rule.latestBuild > 1) {
    errors.push('Add the store link first, or people have nowhere to go.')
  }
  if (rule.title.length > TITLE_MAX) errors.push(`Update title can be at most ${TITLE_MAX} characters.`)
  if (rule.message.length > MESSAGE_MAX) errors.push(`Update message can be at most ${MESSAGE_MAX} characters.`)
  return errors
}

export async function saveRule(platform: Platform, input: RuleInput): Promise<string[]> {
  const errors = validateRule(input)
  if (errors.length) return errors
  const data = await readFile()
  const before = await getRule(platform)
  const unchanged = (Object.keys(input) as (keyof RuleInput)[]).every((k) => before[k] === input[k])
  if (unchanged) return []
  data.updateRules = { ...data.updateRules, [platform]: { ...input, updatedAt: new Date().toISOString() } }
  await writeFile(data)
  return []
}
