import 'server-only'
import { promises as fs } from 'node:fs'
import path from 'node:path'

// The Flutter app lives one folder up from admin/. In the Docker image the
// few files read here are copied to PROJECT_ROOT at build time.
export const REPO_ROOT = process.env.PROJECT_ROOT || path.resolve(/* turbopackIgnore: true */ process.cwd(), '..')

/** Editing pubspec.yaml only makes sense in a local checkout, not on the server. */
export function versionBumpAllowed() {
  return process.env.ALLOW_VERSION_BUMP !== 'false'
}
const PUBSPEC = path.join(REPO_ROOT, 'pubspec.yaml')
const CONSTANTS = path.join(REPO_ROOT, 'lib', 'core', 'constants.dart')
const MANIFEST = path.join(REPO_ROOT, 'assets', 'content', 'manifest.json')
const GRADLE = path.join(REPO_ROOT, 'android', 'app', 'build.gradle.kts')

// No end anchor: keeps the line's own ending (CRLF or LF) untouched on replace.
const PUBSPEC_RE = /^version:[ \t]*(\d+\.\d+\.\d+)\+(\d+)(?=[ \t]*\r?$)/m
const CONSTANTS_RE = /(static const String appVersion = ')([^']*)(';)/
const BUILD_RE = /(static const int appBuild = )(\d+)(;)/

export type ProjectInfo = {
  applicationId: string | null
  pubspecVersion: string | null // 1.0.1
  pubspecBuild: number | null // 3
  constantsVersion: string | null
  constantsBuild: number | null
  contentVersion: string | null
  errors: string[]
}

async function read(file: string) {
  try {
    return await fs.readFile(file, 'utf8')
  } catch {
    return null
  }
}

export async function readProject(): Promise<ProjectInfo> {
  const errors: string[] = []
  const [pubspec, constants, manifest, gradle] = await Promise.all([read(PUBSPEC), read(CONSTANTS), read(MANIFEST), read(GRADLE)])

  const pub = pubspec?.match(PUBSPEC_RE)
  if (!pub) errors.push('Could not read `version:` from pubspec.yaml.')
  const cons = constants?.match(CONSTANTS_RE)
  if (!cons) errors.push('Could not read appVersion from lib/core/constants.dart.')
  let contentVersion: string | null = null
  try {
    contentVersion = manifest ? (JSON.parse(manifest).content_version ?? null) : null
  } catch {
    errors.push('assets/content/manifest.json is not valid JSON.')
  }
  const consBuild = constants?.match(BUILD_RE)
  const appId = gradle?.match(/applicationId\s*=\s*"([^"]+)"/)

  return {
    applicationId: appId?.[1] ?? null,
    pubspecVersion: pub?.[1] ?? null,
    pubspecBuild: pub ? Number(pub[2]) : null,
    constantsVersion: cons?.[2] ?? null,
    constantsBuild: consBuild ? Number(consBuild[2]) : null,
    contentVersion,
    errors,
  }
}

export type BumpKind = 'major' | 'minor' | 'patch' | 'build'

export function nextVersion(version: string, kind: BumpKind) {
  const [major, minor, patch] = version.split('.').map(Number)
  if (kind === 'major') return `${major + 1}.0.0`
  if (kind === 'minor') return `${major}.${minor + 1}.0`
  if (kind === 'patch') return `${major}.${minor}.${patch + 1}`
  return version
}

/**
 * Writes the new version to pubspec.yaml (`version: X.Y.Z+N`) and
 * lib/core/constants.dart (`appVersion`, and `appBuild` when present), keeping them in step.
 */
export async function writeAppVersion(versionName: string, build: number) {
  if (!/^\d{1,4}\.\d{1,4}\.\d{1,4}$/.test(versionName) || !Number.isInteger(build) || build < 1) {
    throw new Error('Invalid version')
  }
  const [pubspec, constants] = await Promise.all([read(PUBSPEC), read(CONSTANTS)])
  if (!pubspec || !PUBSPEC_RE.test(pubspec)) throw new Error('pubspec.yaml version line not found')
  if (!constants || !CONSTANTS_RE.test(constants)) throw new Error('constants.dart appVersion not found')
  await fs.writeFile(PUBSPEC, pubspec.replace(PUBSPEC_RE, `version: ${versionName}+${build}`), 'utf8')
  await fs.writeFile(CONSTANTS, constants.replace(CONSTANTS_RE, `$1${versionName}$3`).replace(BUILD_RE, `$1${build}$3`), 'utf8')
}
