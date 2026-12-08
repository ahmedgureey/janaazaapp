import type { Metadata } from 'next'
import Link from 'next/link'
import './globals.css'
import { authEnabled } from '@/lib/session'
import { logout } from './login/actions'

export const metadata: Metadata = {
  title: 'Hage Janaazo — App versions',
  robots: { index: false, follow: false },
}

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className="min-h-screen antialiased">
        <header className="border-b border-black/10 bg-white">
          <div className="mx-auto flex max-w-6xl items-center justify-between px-6 py-3">
            <Link href="/" className="leading-tight">
              <span className="block text-sm font-semibold text-brand-900">Hage Janaazo</span>
              <span className="block text-xs text-ink-muted">App versions admin</span>
            </Link>
            <div className="flex items-center gap-3">
              <Link href="/releases/new" className="btn">Add release</Link>
              {authEnabled() && (
                <form action={logout}>
                  <button className="text-sm text-ink-muted underline hover:text-ink">Sign out</button>
                </form>
              )}
            </div>
          </div>
        </header>
        <main className="mx-auto max-w-6xl px-6 py-8">{children}</main>
      </body>
    </html>
  )
}
