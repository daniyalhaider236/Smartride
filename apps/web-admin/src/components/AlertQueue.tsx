import { useVirtualizer } from '@tanstack/react-virtual'
import { useRef } from 'react'

import { type Alert, type AlertStatus, TYPE_LABEL } from '../api'
import { useConsole } from '../store'

const FILTERS: (AlertStatus | 'OPEN')[] = ['OPEN', 'NEW', 'ACKNOWLEDGED', 'INVESTIGATING', 'RESOLVED']
const ROW = 76

export function ago(iso: string) {
  const s = Math.max(0, Math.round((Date.now() - new Date(iso).getTime()) / 1000))
  if (s < 60) return `${s}s ago`
  if (s < 3600) return `${Math.round(s / 60)} min ago`
  return `${Math.round(s / 3600)} h ago`
}

// Virtualised (FR13-03): only visible rows are rendered, so a long queue stays responsive.
export default function AlertQueue({ alerts, loading, error }: { alerts: Alert[]; loading: boolean; error: Error | null }) {
  const { filter, setFilter, select } = useConsole()
  const parent = useRef<HTMLDivElement>(null)
  const v = useVirtualizer({ count: alerts.length, getScrollElement: () => parent.current, estimateSize: () => ROW,
    overscan: 8, initialRect: { width: 440, height: 800 } })

  return (
    <>
      <div className="flex flex-wrap gap-xs border-b border-border p-md" role="tablist">
        {FILTERS.map((f) => (
          <button key={f} role="tab" aria-selected={filter === f} onClick={() => setFilter(f)}
            className={`rounded-pill px-md py-xs text-xs font-bold ${filter === f ? 'bg-primary text-on-primary' : 'border border-border text-text-muted'}`}>
            {f === 'OPEN' ? 'Open' : f.charAt(0) + f.slice(1).toLowerCase()}
          </button>
        ))}
      </div>
      {loading && <p className="p-xl text-text-muted">Loading alerts…</p>}
      {error && <p className="p-xl text-warning-text">{error.message}</p>}
      {!loading && !error && alerts.length === 0 && <p className="p-xl text-text-muted">No alerts here.</p>}
      <div ref={parent} className="min-h-0 flex-1 overflow-auto">
        <div style={{ height: v.getTotalSize(), position: 'relative' }}>
          {(v.getVirtualItems().length ? v.getVirtualItems()
            // Before the list has measured its container (first frame, or no layout engine), show the first rows.
            : alerts.slice(0, 30).map((_, index) => ({ index, start: index * ROW }))).map((row) => {
            const a = alerts[row.index]
            return (
              <button key={a.id} onClick={() => select(a.id)} data-testid="alert-row"
                style={{ position: 'absolute', top: row.start, height: ROW, left: 0, right: 0 }}
                className="flex items-center gap-md border-b border-border px-lg text-left hover:bg-canvas">
                <span className={`h-3 w-3 shrink-0 rounded-pill ${a.type === 'SOS' ? 'bg-sos' : 'bg-warning-text'}`} />
                <span className="min-w-0 flex-1">
                  <span className="block truncate font-bold">
                    {TYPE_LABEL[a.type]}{a.reporter ? ` · ${a.reporter}` : ''}
                    {a.escalated && <span className="ml-sm rounded-pill bg-sos px-sm text-xs text-on-sos">ESCALATED</span>}
                  </span>
                  <span className="block truncate text-sm text-text-muted">{a.summary}</span>
                </span>
                <span className="shrink-0 text-right text-xs text-text-muted">
                  <span className="block font-bold text-text">{a.status}</span>{ago(a.created_at)}
                </span>
              </button>
            )
          })}
        </div>
      </div>
    </>
  )
}
