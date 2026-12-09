import 'server-only'
import { randomUUID } from 'node:crypto'
import { promises as fs } from 'node:fs'
import path from 'node:path'

// App-version records live in a JSON file in the repo, so git history is the
// long-term backup and every change is also listed in `history`.
// Bundled copy (committed in admin/data/). Online, RELEASES_DATA_FILE points at
// a persistent volume (e.g. /data/app-releases.json); it is seeded from the
// bundled copy the first time.
const BUNDLED_FILE = path.join(/* turbopackIgnore: true */ process.cwd(), 'data', 'app-releases.json')
export const DATA_FILE = process.env.RELEASES_DATA_FILE || BUNDLED_FILE

export const PLATFORMS = ['android', 'ios'] as const
export const TRACKS = ['internal', 'closed', 'open', 'production'] as const
export const STATUSES = ['preparing', 'uploaded', 'in_review', 'available', 'halted', 'rejected', 'replaced'] as const

export type Platform = (typeof PLATFORMS)[number]
export type Track = (typeof TRACKS)[number]
export type Status = (typeof STATUSES)[number]

export const PLATFORM_LABELS: Record<Platform, string> = { android: 'Android', ios: 'iOS' }
export const TRACK_LABELS: Record<Track, string> = {
  internal: 'Internal testing',
  closed: 'Closed testing',
  open: 'Open testing',
  production: 'Production',
}
export const STATUS_LABELS: Record<Status, string> = {
  preparing: 'Preparing',
  uploaded: 'Uploaded',
  in_review: 'In review',
  available: 'Available to users',
  halted: 'Halted',
  rejected: 'Rejected',
  replaced: 'Replaced',
}

export type ReleaseNotes = { so: string; ar: string; en: string }

export type Release = {
  id: string
  platform: Platform
  versionName: string // e.g. 1.0.1
  buildNumber: number // Android versionCode / iOS build
  track: Track
  status: Status
  rolloutPercent: number | null // staged rollout, production only
  releaseDate: string | null // YYYY-MM-DD
  contentVersion: string // bundled content (assets/content/manifest.json)
  bundleFile: string // e.g. releases/hage-janaazo-1.0.1-3.aab
  notes: ReleaseNotes // store "What's new"
  internalNotes: string
  createdAt: string
  updatedAt: string
}

export type HistoryEntry = {
  at: string
  action: 'created' | 'updated' | 'deleted' | 'version_bumped' | 'update_rule_changed'
  releaseId: string | null
  summary: string
  changes?: Record<string, [unknown, unknown]>
}

/** What the app is told at launch (public endpoint /api/app-versions). */
export type UpdateRule = {
  minBuild: number // builds below this must update (forced)
  latestBuild: number // newest build in the store
  storeUrl: string // where the update screen sends people (https only)
  updatedAt: string | null
}

export type ReleaseData = { releases: Release[]; history: HistoryEntry[]; updateRules: Partial<Record<Platform, UpdateRule>> }

export type ReleaseInput = Omit<Release, 'id' | 'createdAt' | 'updatedAt'>

export async function readData(): Promise<ReleaseData> {
  try {
    const raw = JSON.parse(await fs.readFile(DATA_FILE, 'utf8')) as Partial<ReleaseData>
    return { releases: raw.releases ?? [], history: raw.history ?? [], updateRules: raw.updateRules ?? {} }
  } catch (e) {
    if ((e as NodeJS.ErrnoException).code !== 'ENOENT') throw e
    if (DATA_FILE !== BUNDLED_FILE) {
      try {
        const seed = JSON.parse(await fs.readFile(BUNDLED_FILE, 'utf8')) as ReleaseData
        await writeData(seed)
        return { releases: seed.releases ?? [], history: seed.history ?? [], updateRules: seed.updateRules ?? {} }
      } catch {
        // no bundled copy: start empty
      }
    }
    return { releases: [], history: [], updateRules: {} }
  }
}

export async function writeData(data: ReleaseData) {
  await fs.mkdir(path.dirname(DATA_FILE), { recursive: true })
  const tmp = `${DATA_FILE}.${process.pid}.tmp`
  await fs.writeFile(tmp, JSON.stringify(data, null, 2) + '\n', 'utf8')
  await fs.rename(tmp, DATA_FILE)
}

export function label(r: Pick<Release, 'platform' | 'versionName' | 'buildNumber'>) {
  return `${PLATFORM_LABELS[r.platform]} ${r.versionName} (${r.buildNumber})`
}

export function sortReleases(list: Release[]) {
  return [...list].sort((a, b) => a.platform.localeCompare(b.platform) || b.buildNumber - a.buildNumber)
}

export function maxBuild(list: Release[], platform: Platform) {
  return list.filter((r) => r.platform === platform).reduce((m, r) => Math.max(m, r.buildNumber), 0)
}

/** Returns error messages; empty when the input is valid. */
export function validate(input: ReleaseInput, others: Release[]): string[] {
  const errors: string[] = []
  if (!PLATFORMS.includes(input.platform)) errors.push('Choose a platform.')
  if (!/^\d{1,4}\.\d{1,4}\.\d{1,4}$/.test(input.versionName)) errors.push('Version must look like 1.0.1.')
  if (!Number.isInteger(input.buildNumber) || input.buildNumber < 1 || input.buildNumber > 2_100_000_000)
    errors.push('Build number must be a whole number of 1 or more.')
  if (!TRACKS.includes(input.track)) errors.push('Choose a track.')
  if (!STATUSES.includes(input.status)) errors.push('Choose a status.')
  if (input.rolloutPercent !== null) {
    if (input.track !== 'production') errors.push('Staged rollout % applies to production only.')
    if (!Number.isFinite(input.rolloutPercent) || input.rolloutPercent < 0.01 || input.rolloutPercent > 100)
      errors.push('Rollout must be between 0.01 and 100 %.')
  }
  if (input.releaseDate && !/^\d{4}-\d{2}-\d{2}$/.test(input.releaseDate)) errors.push('Release date must be YYYY-MM-DD.')
  if (input.contentVersion && !/^\d{4}\.\d{2}\.\d{2}-\d{1,6}$/.test(input.contentVersion))
    errors.push('Content version must look like 2026.11.28-4.')
  if (input.bundleFile && (input.bundleFile.includes('..') || input.bundleFile.length > 200))
    errors.push('Bundle file path is not valid.')
  if (others.some((r) => r.platform === input.platform && r.buildNumber === input.buildNumber))
    errors.push(`Build number ${input.buildNumber} is already used for ${PLATFORM_LABELS[input.platform]}. Stores never accept the same build number twice.`)
  return errors
}

function diff(before: Release, after: Release) {
  const changes: Record<string, [unknown, unknown]> = {}
  for (const key of Object.keys(after) as (keyof Release)[]) {
    if (key === 'updatedAt') continue
    if (JSON.stringify(before[key]) !== JSON.stringify(after[key])) changes[key] = [before[key], after[key]]
  }
  return changes
}

export async function createRelease(input: ReleaseInput): Promise<{ id?: string; errors: string[] }> {
  const data = await readData()
  const errors = validate(input, data.releases)
  if (errors.length) return { errors }
  const now = new Date().toISOString()
  const release: Release = { ...input, id: randomUUID(), createdAt: now, updatedAt: now }
  data.releases.push(release)
  data.history.unshift({ at: now, action: 'created', releaseId: release.id, summary: `Added ${label(release)}` })
  await writeData(data)
  return { id: release.id, errors: [] }
}

export async function updateRelease(id: string, input: ReleaseInput): Promise<{ errors: string[] }> {
  const data = await readData()
  const index = data.releases.findIndex((r) => r.id === id)
  if (index < 0) return { errors: ['This release no longer exists.'] }
  const before = data.releases[index]
  const errors = validate(input, data.releases.filter((r) => r.id !== id))
  if (errors.length) return { errors }
  const now = new Date().toISOString()
  const after: Release = { ...before, ...input, id, createdAt: before.createdAt, updatedAt: now }
  const changes = diff(before, after)
  if (Object.keys(changes).length === 0) return { errors: [] }
  data.releases[index] = after
  data.history.unshift({ at: now, action: 'updated', releaseId: id, summary: `Updated ${label(after)}`, changes })
  await writeData(data)
  return { errors: [] }
}

export async function deleteRelease(id: string) {
  const data = await readData()
  const release = data.releases.find((r) => r.id === id)
  if (!release) return
  data.releases = data.releases.filter((r) => r.id !== id)
  data.history.unshift({ at: new Date().toISOString(), action: 'deleted', releaseId: id, summary: `Deleted ${label(release)}`, changes: { record: [release, null] } })
  await writeData(data)
}

export async function logHistory(entry: Omit<HistoryEntry, 'at'>) {
  const data = await readData()
  data.history.unshift({ at: new Date().toISOString(), ...entry })
  await writeData(data)
}
