import { AuthCard } from '@/components/AuthCard'

export default async function NoAccessPage({ searchParams }: { searchParams: Promise<{ reason?: string }> }) {
  const { reason } = await searchParams
  const disabled = reason === 'disabled'
  return (
    <AuthCard
      title={disabled ? 'Account disabled' : 'No admin access'}
      subtitle={
        disabled
          ? 'Your admin account has been disabled. Contact an owner if you think this is a mistake.'
          : 'This account has no open invitation. Ask an owner to invite your email address, then use the link in the invitation email.'
      }
    >
      <form action="/auth/signout" method="post">
        <button className="btn-ghost w-full">Sign out</button>
      </form>
    </AuthCard>
  )
}
