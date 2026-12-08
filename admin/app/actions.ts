'use server'
import { revalidatePath } from 'next/cache'
import { redirect } from 'next/navigation'
import {
  createRelease, deleteRelease, logHistory, maxBuild, readData, updateRelease,
  type Platform, type ReleaseInput, type Status, type Track,
} from '@/lib/releases'
import { nextVersion, readProject, versionBumpAllowed, writeAppVersion, type BumpKind } from '@/lib/project'

// `values` and `attempt` let the form show what was typed after an error
// (React resets forms after an action).
export type FormState = { errors: string[]; values?: ReleaseInput & { id?: string }; attempt?: number }

function str(form: FormData, key: string) {
  return String(form.get(key) ?? '').trim()
}

function toInput(form: FormData): ReleaseInput {
  const rollout = str(form, 'rolloutPercent')
  return {
    platform: str(form, 'platform') as Platform,
    versionName: str(form, 'versionName'),
    buildNumber: Number(str(form, 'buildNumber')),
    track: str(form, 'track') as Track,
    status: str(form, 'status') as Status,
    rolloutPercent: rollout === '' ? null : Number(rollout),
    releaseDate: str(form, 'releaseDate') || null,
    contentVersion: str(form, 'contentVersion'),
    bundleFile: str(form, 'bundleFile'),
    notes: { so: str(form, 'notes_so'), ar: str(form, 'notes_ar'), en: str(form, 'notes_en') },
    internalNotes: str(form, 'internalNotes'),
  }
}

export async function saveRelease(_prev: FormState, form: FormData): Promise<FormState> {
  const id = str(form, 'id')
  const input = toInput(form)
  const { errors } = id ? await updateRelease(id, input) : await createRelease(input)
  if (errors.length) return { errors, values: { ...input, id: id || undefined }, attempt: (_prev.attempt ?? 0) + 1 }
  revalidatePath('/', 'layout')
  redirect('/')
}

export async function removeRelease(form: FormData) {
  await deleteRelease(str(form, 'id'))
  revalidatePath('/', 'layout')
  redirect('/')
}

/** Raises the app version in pubspec.yaml and constants.dart for the next build. */
export async function bumpVersion(_prev: FormState, form: FormData): Promise<FormState> {
  if (!versionBumpAllowed()) return { errors: ['Changing the version is only possible in the local admin (your computer).'] }
  const kind = str(form, 'kind') as BumpKind
  if (!['major', 'minor', 'patch', 'build'].includes(kind)) return { errors: ['Choose what to increase.'] }
  const project = await readProject()
  if (!project.pubspecVersion || project.pubspecBuild === null) return { errors: project.errors }
  const data = await readData()
  const build = Math.max(project.pubspecBuild, maxBuild(data.releases, 'android'), maxBuild(data.releases, 'ios')) + 1
  const versionName = nextVersion(project.pubspecVersion, kind)
  try {
    await writeAppVersion(versionName, build)
  } catch (e) {
    return { errors: [(e as Error).message] }
  }
  await logHistory({
    action: 'version_bumped',
    releaseId: null,
    summary: `App version set to ${versionName}+${build} in pubspec.yaml and constants.dart`,
    changes: { version: [`${project.pubspecVersion}+${project.pubspecBuild}`, `${versionName}+${build}`] },
  })
  revalidatePath('/', 'layout')
  return { errors: [] }
}
