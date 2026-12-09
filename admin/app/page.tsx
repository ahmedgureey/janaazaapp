import Link from 'next/link'
import { readData, sortReleases, maxBuild, TRACK_LABELS, PLATFORM_LABELS, type Release } from '@/lib/releases'
import { readProject, nextVersion, versionBumpAllowed } from '@/lib/project'
import { StatusBadge } from '@/components/StatusBadge'
import { BumpVersionForm } from '@/components/BumpVersionForm'
import { formatDate, formatDateTime, timeAgo } from '@/lib/format'
import { UpdateRuleCard } from '@/components/UpdateRuleCard'
import { highestAvailableBuild, ruleFor } from '@/lib/updateRules'

export const dynamic = 'force-dynamic'

export default async function HomePage() {
  const [data, project] = await Promise.all([readData(), readProject()])
  const releases = sortReleases(data.releases)
  const highestBuild = Math.max(maxBuild(data.releases, 'android'), maxBuild(data.releases, 'ios'))

  // Checks that catch the usual release mistakes.
  const warnings: string[] = [...project.errors]
  const current = project.pubspecVersion && project.pubspecBuild !== null ? `${project.pubspecVersion}+${project.pubspecBuild}` : null
  if (project.pubspecVersion && project.constantsVersion && project.pubspecVersion !== project.constantsVersion)
    warnings.push(`pubspec.yaml says ${project.pubspecVersion} but constants.dart appVersion says ${project.constantsVersion}. Keep them equal.`)
  if (project.pubspecBuild !== null && project.constantsBuild !== null && project.pubspecBuild !== project.constantsBuild)
    warnings.push(`pubspec.yaml build is ${project.pubspecBuild} but constants.dart appBuild is ${project.constantsBuild}. Keep them equal (the update check uses appBuild).`)
  if (project.pubspecBuild !== null && project.pubspecBuild < highestBuild)
    warnings.push(`pubspec.yaml build ${project.pubspecBuild} is lower than build ${highestBuild} already recorded. The store will refuse it; set the next version below.`)
  const currentRecorded = data.releases.find((r) => r.platform === 'android' && r.buildNumber === project.pubspecBuild)
  if (current && !currentRecorded && project.pubspecBuild! >= highestBuild)
    warnings.push(`The current build ${current} has no Android release record yet.`)

  const liveByTrack = (['production', 'open', 'closed', 'internal'] as const).map((track) => ({
    track,
    release: releases.find((r) => r.platform === 'android' && r.track === track && r.status === 'available')
      ?? releases.find((r) => r.platform === 'android' && r.track === track && r.status !== 'replaced' && r.status !== 'rejected'),
  }))

  const base = project.pubspecVersion ?? '1.0.0'
  const nextBuild = Math.max(project.pubspecBuild ?? 0, highestBuild) + 1
  const previews = Object.fromEntries((['build', 'patch', 'minor', 'major'] as const).map((k) => [k, `${nextVersion(base, k)}+${nextBuild}`]))

  return (
    <div className="space-y-8">
      <section className="grid gap-4 lg:grid-cols-3">
        <div className="card lg:col-span-1">
          <h2 className="text-xs font-semibold uppercase tracking-wide text-ink-muted">{versionBumpAllowed() ? 'Current code' : 'Code in this deployment'}</h2>
          <div className="mt-1 font-mono text-3xl font-semibold text-brand-900">{current ?? '—'}</div>
          <dl className="mt-3 space-y-1 text-sm">
            <Row label="App ID" value={project.applicationId ?? '—'} mono />
            <Row label="constants.dart" value={project.constantsVersion ? `${project.constantsVersion}${project.constantsBuild !== null ? `+${project.constantsBuild}` : ''}` : '—'} mono />
            <Row label="Bundled content" value={project.contentVersion ?? '—'} mono />
          </dl>
          {current && !currentRecorded && project.pubspecBuild! >= highestBuild && (
            <Link href="/releases/new?from=code" className="btn mt-4 w-full">Record this build</Link>
          )}
        </div>

        <div className="card lg:col-span-2">
          <h2 className="text-xs font-semibold uppercase tracking-wide text-ink-muted">Google Play tracks</h2>
          <div className="mt-3 grid gap-3 sm:grid-cols-2">
            {liveByTrack.map(({ track, release }) => (
              <div key={track} className="rounded-lg border border-black/10 p-3">
                <div className="text-xs text-ink-muted">{TRACK_LABELS[track]}</div>
                {release ? (
                  <Link href={`/releases/${release.id}`} className="mt-1 flex items-center justify-between gap-2 hover:underline">
                    <span className="font-mono font-medium">{release.versionName} ({release.buildNumber})</span>
                    <StatusBadge status={release.status} />
                  </Link>
                ) : <div className="mt-1 text-sm text-ink-muted">Nothing on this track</div>}
              </div>
            ))}
          </div>
        </div>
      </section>

      {warnings.length > 0 && (
        <section role="status" className="rounded-xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-900">
          <h2 className="font-semibold">Check before the next upload</h2>
          <ul className="mt-1 list-disc space-y-1 pl-5">{warnings.map((w) => <li key={w}>{w}</li>)}</ul>
        </section>
      )}

      <section aria-labelledby="update-rules" className="space-y-3">
        <div>
          <h2 id="update-rules" className="font-semibold">Update rules</h2>
          <p className="text-sm text-ink-muted">
            Minimum and latest builds the server tells the app about. Builds below the minimum show only the “Update needed” screen.
            Read by the app at <code>/api/app-versions</code> (builds 1.0.1+4 and later).
          </p>
        </div>
        <div className="grid gap-4 lg:grid-cols-2">
          {(['android', 'ios'] as const).map((platform) => {
            const rule = ruleFor(data.updateRules, data.releases, platform)
            return (
              <UpdateRuleCard
                key={platform}
                platform={platform}
                label={PLATFORM_LABELS[platform]}
                minBuild={rule.minBuild}
                latestBuild={rule.latestBuild}
                storeUrl={rule.storeUrl}
                updatedText={timeAgo(rule.updatedAt)}
                liveBuild={highestAvailableBuild(data.releases, platform)}
              />
            )
          })}
        </div>
      </section>

      <section className="card">
        <div className="flex items-baseline justify-between">
          <h2 className="font-semibold">All releases</h2>
          <span className="text-xs text-ink-muted">{releases.length} recorded</span>
        </div>
        {releases.length === 0 ? (
          <p className="mt-4 text-sm text-ink-muted">No releases recorded yet.</p>
        ) : (
          <div className="mt-4 overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead className="text-xs uppercase tracking-wide text-ink-muted">
                <tr className="border-b border-black/10">
                  <th className="py-2 pr-4 font-medium">Version</th>
                  <th className="py-2 pr-4 font-medium">Platform</th>
                  <th className="py-2 pr-4 font-medium">Track</th>
                  <th className="py-2 pr-4 font-medium">Status</th>
                  <th className="py-2 pr-4 font-medium">Released</th>
                  <th className="py-2 pr-4 font-medium">Content</th>
                  <th className="py-2 font-medium"><span className="sr-only">Edit</span></th>
                </tr>
              </thead>
              <tbody>
                {releases.map((r) => <ReleaseRow key={r.id} r={r} />)}
              </tbody>
            </table>
          </div>
        )}
      </section>

      {versionBumpAllowed() && <section className="card">
        <h2 className="font-semibold">Prepare the next version</h2>
        <p className="mt-1 text-sm text-ink-muted">
          Updates <code>pubspec.yaml</code> and <code>lib/core/constants.dart</code> (<code>appVersion</code> and <code>appBuild</code>) together. The build number is always one higher than any build so far.
        </p>
        <div className="mt-4"><BumpVersionForm current={current ?? '—'} previews={previews} /></div>
      </section>}

      <section className="card">
        <h2 className="font-semibold">Change history</h2>
        {data.history.length === 0 ? (
          <p className="mt-2 text-sm text-ink-muted">No changes yet.</p>
        ) : (
          <ul className="mt-3 divide-y divide-black/5 text-sm">
            {data.history.slice(0, 25).map((h, i) => (
              <li key={i} className="flex items-baseline justify-between gap-4 py-2">
                <span>
                  {h.summary}
                  {h.changes && (h.action === 'updated' || h.action === 'update_rule_changed') && (
                    <span className="text-ink-muted"> — {Object.entries(h.changes).map(([k, [a, b]]) => `${k}: ${show(a)} → ${show(b)}`).join('; ')}</span>
                  )}
                </span>
                <time dateTime={h.at} className="shrink-0 text-xs text-ink-muted">{formatDateTime(h.at)}</time>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  )
}

function show(v: unknown) {
  if (v === null || v === '' || v === undefined) return '—'
  const s = typeof v === 'object' ? JSON.stringify(v) : String(v)
  return s.length > 40 ? `${s.slice(0, 40)}…` : s
}

function ReleaseRow({ r }: { r: Release }) {
  return (
    <tr className="border-b border-black/5 last:border-0">
      <td className="py-2 pr-4 font-mono font-medium">{r.versionName} <span className="text-ink-muted">({r.buildNumber})</span></td>
      <td className="py-2 pr-4">{PLATFORM_LABELS[r.platform]}</td>
      <td className="py-2 pr-4">{TRACK_LABELS[r.track]}{r.rolloutPercent !== null ? ` · ${r.rolloutPercent}%` : ''}</td>
      <td className="py-2 pr-4"><StatusBadge status={r.status} /></td>
      <td className="py-2 pr-4">{formatDate(r.releaseDate)}</td>
      <td className="py-2 pr-4 font-mono text-xs">{r.contentVersion || '—'}</td>
      <td className="py-2 text-right"><Link href={`/releases/${r.id}`} className="text-brand-700 underline">Edit</Link></td>
    </tr>
  )
}

function Row({ label, value, mono }: { label: string; value: string; mono?: boolean }) {
  return (
    <div className="flex justify-between gap-3">
      <dt className="text-ink-muted">{label}</dt>
      <dd className={mono ? 'font-mono' : ''}>{value}</dd>
    </div>
  )
}
