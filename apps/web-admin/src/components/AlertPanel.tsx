import { useMutation, useQueryClient } from '@tanstack/react-query'
import { useState } from 'react'

import { api, type Alert, NEXT, type Staff, TYPE_LABEL } from '../api'
import { ago } from './AlertQueue'

const ACTION: Record<string, string> = { ACKNOWLEDGED: 'Acknowledge', INVESTIGATING: 'Start investigating', RESOLVED: 'Resolve' }
const REVEAL_ROLES = ['safety_officer', 'super_admin']

export default function AlertPanel({ alert, staff, onClose }: { alert: Alert; staff: Staff; onClose: () => void }) {
  const qc = useQueryClient()
  const next = NEXT[alert.status]
  const [note, setNote] = useState('')
  const [reason, setReason] = useState('')
  const [phone, setPhone] = useState<string | null>(null)
  const move = useMutation({
    mutationFn: () => api.transition(alert.id, next!, note),
    onSuccess: () => { setNote(''); qc.invalidateQueries({ queryKey: ['alerts'] }) },
  })
  const reveal = useMutation({
    mutationFn: () => api.revealPhone(alert.id, reason),
    onSuccess: (d) => setPhone(d.phone_e164),
  })
  const canReveal = REVEAL_ROLES.includes(staff.role)

  return (
    <section className="flex min-h-0 flex-1 flex-col overflow-auto p-xl" aria-label="Alert details">
      <button onClick={onClose} className="mb-lg self-start text-sm text-text-muted hover:text-text">← Back to queue</button>
      <p className={`text-xs font-bold ${alert.type === 'SOS' ? 'text-sos' : 'text-warning-text'}`}>{TYPE_LABEL[alert.type]}</p>
      <h2 className="text-2xl font-extrabold">{alert.reporter ?? 'Trip alert'}</h2>
      <p className="mb-lg text-sm text-text-muted">{alert.summary} · raised {ago(alert.created_at)}</p>
      <dl className="mb-xl grid grid-cols-[auto_1fr] gap-x-lg gap-y-xs text-sm">
        <dt className="text-text-muted">Status</dt><dd className="font-bold">{alert.status}{alert.escalated ? ' · escalated' : ''}</dd>
        <dt className="text-text-muted">Trip</dt><dd>{alert.trip_id ? `${alert.trip_status ?? ''} · ${alert.trip_id.slice(0, 8)}` : 'none'}</dd>
        <dt className="text-text-muted">Where</dt>
        <dd>{alert.location ? `${alert.location.lat.toFixed(5)}, ${alert.location.lng.toFixed(5)}` : 'no position'}</dd>
      </dl>

      {alert.can_reveal_phone && (
        <div className="mb-xl rounded-inner border border-border p-lg">
          <p className="mb-sm font-bold">Phone number</p>
          {phone ? (
            <a href={`tel:${phone}`} className="text-lg font-bold text-primary">{phone}</a>
          ) : canReveal ? (
            <>
              <input value={reason} onChange={(e) => setReason(e.target.value)} placeholder="Reason (saved in the audit log)"
                className="mb-sm w-full rounded-inner border border-border bg-canvas px-md py-sm" />
              <button disabled={reason.trim().length < 3 || reveal.isPending} onClick={() => reveal.mutate()}
                className="rounded-button border border-border px-lg py-sm font-bold disabled:opacity-50">Reveal (audited)</button>
            </>
          ) : (
            <p className="text-sm text-text-muted">Only a safety officer can reveal phone numbers.</p>
          )}
          {reveal.error && <p className="mt-sm text-sm text-warning-text">{(reveal.error as Error).message}</p>}
        </div>
      )}

      {next && (
        <div className="mb-xl">
          {next === 'RESOLVED' && (
            <textarea value={note} onChange={(e) => setNote(e.target.value)} placeholder="What happened? (required)"
              className="mb-sm h-24 w-full rounded-inner border border-border bg-canvas px-md py-sm" />
          )}
          <button disabled={move.isPending || (next === 'RESOLVED' && !note.trim())} onClick={() => move.mutate()}
            className="w-full rounded-button bg-primary py-md font-bold text-on-primary disabled:opacity-50">
            {ACTION[next]}
          </button>
          {move.error && <p className="mt-sm text-sm text-warning-text">{(move.error as Error).message}</p>}
        </div>
      )}

      <p className="mb-sm font-bold">History</p>
      {alert.history.length === 0 && <p className="text-sm text-text-muted">No action yet.</p>}
      <ol className="space-y-sm text-sm">
        {alert.history.map((h, i) => (
          <li key={i} className="rounded-inner border border-border p-md">
            <span className="font-bold">{h.to}</span> by {h.by} · {ago(h.at)}
            {h.note && <p className="text-text-muted">{h.note}</p>}
          </li>
        ))}
      </ol>
    </section>
  )
}
