'use server'
import { revalidatePath } from 'next/cache'
import { PLATFORMS, saveRule, type Platform } from '@/lib/updateRules'

export type RuleValues = { minBuild: string; latestBuild: string; force: boolean; storeUrl: string; title: string; message: string }
// `values` lets the form keep what was typed after an error (React resets forms after an action).
export type RuleFormState = { errors: string[]; saved?: number; values?: RuleValues }

function str(form: FormData, key: string) {
  return String(form.get(key) ?? '').trim()
}

/** Saves the update rule for one platform (what /api/app-versions returns). */
export async function saveUpdateRule(prev: RuleFormState, form: FormData): Promise<RuleFormState> {
  const platform = str(form, 'platform') as Platform
  if (!PLATFORMS.includes(platform)) return { errors: ['Unknown platform.'] }
  const values: RuleValues = {
    minBuild: str(form, 'minBuild'),
    latestBuild: str(form, 'latestBuild'),
    force: form.get('force') === 'on',
    storeUrl: str(form, 'storeUrl'),
    title: str(form, 'title'),
    message: str(form, 'message'),
  }
  const errors = await saveRule(platform, {
    ...values,
    minBuild: Number(values.minBuild),
    latestBuild: Number(values.latestBuild),
  })
  if (errors.length) return { errors, values, saved: prev.saved }
  revalidatePath('/')
  return { errors: [], saved: (prev.saved ?? 0) + 1 }
}
