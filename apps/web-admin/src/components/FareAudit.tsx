import { useQuery } from '@tanstack/react-query'
import { useState } from 'react'

import { api, type FareAudit, type FareBid } from '../api'
import { ago } from './AlertQueue'

const ACTION: Record<FareBid['action'], string> = {
  offer: 'offered', counter: 'countered', accept: 'accepted', reject: 'declined', baseline: 'took the fair price',
}

function pct(v: number | null) {
  if (v === null) return ''
  return `${v > 0 ? '+' : ''}${v.toFixed(0)}%`
}

// Fare audit (Task-2.6; FR09-02, genesis Q1.11): bids more than 30% from the fuel baseline are flagged for review.
export default function FareAuditView() {
  const [flaggedOnly, setFlaggedOnly] = useState(true)
  const list = useQuery({ queryKey: ['fares', flaggedOnly], queryFn: () => api.fares(flaggedOnly), refetchInterval: 15000 })

  return (
    <main className="min-h-0 overflow-auto p-xl">
      <div className="mb-lg flex items-center justify-between">
        <div>
          <h1 className="text-xl font-extrabold">Fare audit</h1>
          <p className="text-sm text-text-muted">Offers and counters against the fuel baseline. More than 30% off is flagged.</p>
        </div>
        <label className="flex items-center gap-sm text-sm">
          <input type="checkbox" checked={flaggedOnly} onChange={(e) => setFlaggedOnly(e.target.checked)} />
          Flagged only
        </label>
      </div>
      {list.isLoading && <p className="text-text-muted">Loading fares…</p>}
      {list.error && <p className="text-warning-text">{(list.error as Error).message}</p>}
      {list.data?.length === 0 && <p className="text-text-muted">{flaggedOnly ? 'No flagged fares.' : 'No fares yet.'}</p>}
      <ul className="grid gap-md">
        {list.data?.map((f) => <FareRow key={f.id} fare={f} />)}
      </ul>
    </main>
  )
}

function FareRow({ fare: f }: { fare: FareAudit }) {
  return (
    <li className="rounded-card border border-border bg-card p-lg" data-testid="fare-row">
      <div className="flex items-baseline justify-between gap-md">
        <p className="font-bold">
          {f.rider} → {f.driver}
          {f.flagged && <span className="ml-sm rounded-pill bg-warning-surface px-sm py-xxs text-xs text-warning-text">Flagged</span>}
        </p>
        <p className="text-sm text-text-muted">{f.status}{f.agreed_pkr !== null ? ` · PKR ${f.agreed_pkr}` : ''} · {ago(f.created_at)}</p>
      </div>
      <p className="mt-xs text-sm text-text-muted">
        {f.distance_km} km · fuel PKR {f.fuel_cost_pkr} · fair PKR {f.market_fair_pkr} (range {f.fair_low_pkr}–{f.fair_high_pkr})
      </p>
      <table className="mt-md w-full text-sm">
        <thead className="text-left text-text-muted">
          <tr><th className="font-medium">Who</th><th className="font-medium">Action</th><th className="font-medium">Amount</th><th className="font-medium">vs fair</th></tr>
        </thead>
        <tbody>
          {f.bids.map((b, i) => (
            <tr key={i} className={b.flagged ? 'text-warning-text' : ''}>
              <td>{b.by === 'rider' ? f.rider : f.driver}</td>
              <td>{ACTION[b.action]}</td>
              <td>{b.amount_pkr !== null ? `PKR ${b.amount_pkr}` : '—'}</td>
              <td>{pct(b.deviation_pct)}{b.flagged ? ' ⚑' : ''}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </li>
  )
}
