import { useQueryClient } from '@tanstack/react-query'
import { useState, type FormEvent } from 'react'

import { api } from '../api'

export default function Login() {
  const qc = useQueryClient()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)

  async function submit(e: FormEvent) {
    e.preventDefault()
    setBusy(true)
    setError(null)
    try {
      await api.login(email, password)
      await qc.invalidateQueries({ queryKey: ['me'] })
    } catch (err) {
      setError((err as Error).message)
    } finally {
      setBusy(false)
    }
  }

  return (
    <main className="flex min-h-full items-center justify-center p-xl">
      <form onSubmit={submit} className="w-96 max-w-full rounded-card border border-border bg-card p-xxl shadow-xl">
        <div className="mb-xxl flex items-center gap-sm">
          <span className="grid h-10 w-10 place-items-center rounded-inner bg-brand-teal text-lg font-extrabold">S</span>
          <div>
            <p className="text-lg font-extrabold">Smart<span className="text-primary">Ride</span></p>
            <p className="text-sm text-text-muted">Dispatcher console</p>
          </div>
        </div>
        <label className="mb-xs block text-sm text-text-muted" htmlFor="email">Email</label>
        <input id="email" type="email" autoComplete="username" required value={email}
          onChange={(e) => setEmail(e.target.value)}
          className="mb-lg w-full rounded-inner border border-border bg-canvas px-md py-sm outline-none focus:border-focus-ring" />
        <label className="mb-xs block text-sm text-text-muted" htmlFor="password">Password</label>
        <input id="password" type="password" autoComplete="current-password" required value={password}
          onChange={(e) => setPassword(e.target.value)}
          className="mb-lg w-full rounded-inner border border-border bg-canvas px-md py-sm outline-none focus:border-focus-ring" />
        {error && <p role="alert" className="mb-lg text-sm text-warning-text">{error}</p>}
        <button disabled={busy}
          className="w-full rounded-button bg-primary py-md font-bold text-on-primary disabled:opacity-60">
          {busy ? 'Signing in…' : 'Sign in'}
        </button>
      </form>
    </main>
  )
}
