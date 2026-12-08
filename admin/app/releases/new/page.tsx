import { ReleaseForm } from '@/components/ReleaseForm'
import { readData, maxBuild } from '@/lib/releases'
import { readProject } from '@/lib/project'
import { platformOptions, statusOptions, trackOptions } from '@/lib/options'

export const dynamic = 'force-dynamic'

export default async function NewReleasePage({ searchParams }: { searchParams: Promise<{ from?: string }> }) {
  const { from } = await searchParams
  const [data, project] = await Promise.all([readData(), readProject()])
  const fromCode = from === 'code' && project.pubspecVersion && project.pubspecBuild !== null
  const version = project.pubspecVersion ?? ''
  const build = fromCode ? project.pubspecBuild! : maxBuild(data.releases, 'android') + 1

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold">Add release</h1>
        <p className="text-sm text-ink-muted">Record a build you uploaded (or are about to upload) to a store.</p>
      </div>
      <ReleaseForm
        platforms={platformOptions}
        tracks={trackOptions}
        statuses={statusOptions}
        values={{
          platform: 'android',
          versionName: version,
          buildNumber: build,
          track: 'internal',
          status: 'preparing',
          rolloutPercent: null,
          releaseDate: null,
          contentVersion: project.contentVersion ?? '',
          bundleFile: version ? `releases/hage-janaazo-${version}-${build}.aab` : '',
          notes: { so: '', ar: '', en: '' },
          internalNotes: '',
        }}
      />
    </div>
  )
}
