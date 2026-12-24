import { PLATFORMS, PLATFORM_LABELS, getRule } from '@/lib/updateRules'
import { UpdateRuleCard } from '@/components/UpdateRuleCard'
import { timeAgo } from '@/lib/format'

export const dynamic = 'force-dynamic'

export default async function HomePage() {
  const rules = await Promise.all(PLATFORMS.map(async (platform) => ({ platform, rule: await getRule(platform) })))
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl font-semibold text-ink">App versions</h1>
        <p className="mt-1 text-sm text-ink-muted">
          Which builds of the Hage Janaazo app may still be used. Turn on Force update to make everyone on an older build update.
        </p>
      </div>
      {rules.map(({ platform, rule }) => (
        <UpdateRuleCard
          key={platform}
          platform={platform}
          label={PLATFORM_LABELS[platform]}
          rule={{ minBuild: rule.minBuild, latestBuild: rule.latestBuild, force: rule.force, storeUrl: rule.storeUrl, title: rule.title, message: rule.message }}
          updatedText={timeAgo(rule.updatedAt)}
        />
      ))}
    </div>
  )
}
