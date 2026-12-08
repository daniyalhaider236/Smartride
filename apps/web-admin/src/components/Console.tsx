import { useQuery, useQueryClient } from '@tanstack/react-query'
import { useEffect, useRef, useState } from 'react'

import { api, type Alert, type Staff, TYPE_LABEL } from '../api'
import { useConsole } from '../store'
import AlertPanel from './AlertPanel'
import AlertQueue from './AlertQueue'
import FleetMap from './FleetMap'
import FareAuditView from './FareAudit'
import Verifications from './Verifications'

const POLL_MS = 5000 // ADR-0010: polling until the WebSocket gateway exists

function beep() {
  try {
    const ctx = new AudioContext()
    const o = ctx.createOscillator()
    o.frequency.value = 880
    o.connect(ctx.destination)
    o.start()
    o.stop(ctx.currentTime + 0.25)
  } catch {
    // audio is a convenience; the banner is the alert
  }
}

export default function Console({ staff }: { staff: Staff }) {
  const qc = useQueryClient()
  const { filter, selected, select, view, setView } = useConsole()
  const alerts = useQuery({
    queryKey: ['alerts', filter],
    queryFn: () => api.alerts(filter === 'OPEN' ? undefined : filter),
    refetchInterval: POLL_MS,
  })
  const fleet = useQuery({ queryKey: ['fleet'], queryFn: api.fleet, refetchInterval: POLL_MS })
  const seen = useRef<Set<string> | null>(null)
  const [banner, setBanner] = useState<Alert | null>(null)

  // New alert since the last poll: banner, beep, and the map focuses on it (TC-12 step 2).
  useEffect(() => {
    if (!alerts.data || filter !== 'OPEN') return
    const ids = new Set(alerts.data.map((a) => a.id))
    if (seen.current) {
      const fresh = alerts.data.find((a) => a.status === 'NEW' && !seen.current!.has(a.id))
      if (fresh) {
        setBanner(fresh)
        beep()
      }
    }
    seen.current = ids
  }, [alerts.data, filter])

  const current = alerts.data?.find((a) => a.id === selected) ?? null

  async function signOut() {
    await api.logout().catch(() => null)
    qc.removeQueries({ predicate: (q) => q.queryKey[0] !== 'me' })
    await qc.resetQueries({ queryKey: ['me'] })
  }

  return (
    <div className="grid h-full grid-rows-[auto_1fr]">
      <header className="flex items-center justify-between border-b border-border bg-card px-xl py-md">
        <div className="flex items-center gap-sm">
          <span className="grid h-8 w-8 place-items-center rounded-inner bg-brand-teal font-extrabold">S</span>
          <p className="font-extrabold">Smart<span className="text-primary">Ride</span>
            <span className="ml-sm font-medium text-text-muted">Dispatcher</span></p>
          <nav className="ml-xl flex gap-xs" aria-label="Console sections">
            {(['incidents', 'verifications', 'fares'] as const).map((v) => (
              <button key={v} onClick={() => setView(v)} aria-current={view === v ? 'page' : undefined}
                className={`rounded-pill px-md py-xs text-sm font-bold ${view === v ? 'bg-primary text-on-primary' : 'text-text-muted hover:text-text'}`}>
                {{ incidents: 'Incidents', verifications: 'Driver verification', fares: 'Fare audit' }[v]}
              </button>
            ))}
          </nav>
        </div>
        <div className="flex items-center gap-lg text-sm">
          <span className="text-text-muted">{fleet.data?.length ?? 0} trips live · {alerts.data?.length ?? 0} alerts</span>
          <span>{staff.display_name} <span className="text-text-muted">({staff.role.replace('_', ' ')})</span></span>
          <button onClick={signOut} className="rounded-inner border border-border px-md py-xs hover:bg-canvas">Sign out</button>
        </div>
      </header>
      {banner && (
        <button onClick={() => { select(banner.id); setBanner(null) }} role="alert"
          className="fixed left-1/2 top-16 z-20 -translate-x-1/2 rounded-card bg-sos px-xl py-md font-bold text-on-sos shadow-2xl">
          New {TYPE_LABEL[banner.type]}{banner.reporter ? ` from ${banner.reporter}` : ''}: open it
        </button>
      )}
      {view === 'fares' ? <FareAuditView /> : view === 'verifications' ? <Verifications staff={staff} /> : (
      <main className="grid min-h-0 grid-cols-[1fr_440px]">
        <FleetMap fleet={fleet.data ?? []} alerts={alerts.data ?? []} focus={banner ?? current} onPick={select} />
        <aside className="flex min-h-0 flex-col border-l border-border bg-card">
          {current ? (
            <AlertPanel alert={current} staff={staff} onClose={() => select(null)} />
          ) : (
            <AlertQueue alerts={alerts.data ?? []} loading={alerts.isLoading} error={alerts.error as Error | null} />
          )}
        </aside>
      </main>
      )}
    </div>
  )
}
