'use client'
import Link from 'next/link'
import { usePathname } from 'next/navigation'

type Item = { href: string; label: string; phase?: number }

// Items with `phase` are planned (ADMIN_PANEL_PLAN.md §5) and not built yet.
const SECTIONS: { title: string; items: Item[] }[] = [
  { title: 'Overview', items: [{ href: '/', label: 'Dashboard' }] },
  {
    title: 'Content',
    items: [
      { href: '/content', label: 'Content', phase: 3 },
      { href: '/review', label: 'Scholar review', phase: 3 },
      { href: '/versions', label: 'Content versions', phase: 4 },
    ],
  },
  {
    title: 'App',
    items: [
      { href: '/releases', label: 'App versions', phase: 5 },
      { href: '/users', label: 'App users', phase: 5 },
    ],
  },
  {
    title: 'Organisation',
    items: [
      { href: '/admins', label: 'Admins', phase: 2 },
      { href: '/teams', label: 'Teams', phase: 2 },
      { href: '/audit', label: 'Audit log', phase: 2 },
    ],
  },
  { title: 'You', items: [{ href: '/account', label: 'My account' }] },
]

export function Sidebar({ name, email }: { name: string; email: string }) {
  const path = usePathname()
  return (
    <aside className="flex w-60 shrink-0 flex-col border-r border-black/10 bg-white">
      <div className="border-b border-black/10 px-5 py-4">
        <div className="text-sm font-semibold text-brand-900">Hage Janaazo</div>
        <div className="text-xs text-ink-muted">Admin panel</div>
      </div>
      <nav className="flex-1 space-y-5 overflow-y-auto px-3 py-4" aria-label="Main">
        {SECTIONS.map((s) => (
          <div key={s.title}>
            <div className="px-2 pb-1 text-[11px] font-semibold uppercase tracking-wider text-ink-muted">{s.title}</div>
            <ul>
              {s.items.map((item) => {
                const active = item.href === '/' ? path === '/' : path.startsWith(item.href)
                if (item.phase) {
                  return (
                    <li key={item.href} className="flex items-center justify-between rounded-lg px-2 py-1.5 text-sm text-ink-muted/70">
                      <span>{item.label}</span>
                      <span className="rounded bg-sand-100 px-1.5 text-[10px] text-sand-500">Phase {item.phase}</span>
                    </li>
                  )
                }
                return (
                  <li key={item.href}>
                    <Link
                      href={item.href}
                      aria-current={active ? 'page' : undefined}
                      className={`block rounded-lg px-2 py-1.5 text-sm ${active ? 'bg-brand-100 font-medium text-brand-900' : 'hover:bg-brand-50'}`}
                    >
                      {item.label}
                    </Link>
                  </li>
                )
              })}
            </ul>
          </div>
        ))}
      </nav>
      <div className="border-t border-black/10 px-5 py-3 text-xs">
        <div className="truncate font-medium">{name || email}</div>
        <div className="truncate text-ink-muted">{email}</div>
        <form action="/auth/signout" method="post" className="mt-2">
          <button className="text-ink-muted underline hover:text-ink">Sign out</button>
        </form>
      </div>
    </aside>
  )
}
