import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { useState } from 'react'

import { api, type Staff, type VerificationDoc, type VerificationStatus } from '../api'
import { useConsole } from '../store'
import { ago } from './AlertQueue'

const REVIEW_ROLES = ['safety_officer', 'super_admin']
const TABS: VerificationStatus[] = ['pending', 'approved', 'rejected']

// Driver document review (Task-2.2; FR02-02 side-by-side review, FR02-03 audited reveal; UC02 steps 4-5).
export default function Verifications({ staff }: { staff: Staff }) {
  const { driver, selectDriver } = useConsole()
  const [tab, setTab] = useState<VerificationStatus>('pending')
  const list = useQuery({ queryKey: ['verifications', tab], queryFn: () => api.verifications(tab), refetchInterval: 15000 })

  return (
    <main className="grid min-h-0 grid-cols-[360px_1fr]">
      <aside className="flex min-h-0 flex-col border-r border-border bg-card" aria-label="Verification queue">
        <div className="flex gap-xs border-b border-border p-md" role="tablist">
          {TABS.map((t) => (
            <button key={t} role="tab" aria-selected={tab === t} onClick={() => { setTab(t); selectDriver(null) }}
              className={`rounded-pill px-md py-xs text-xs font-bold ${tab === t ? 'bg-primary text-on-primary' : 'border border-border text-text-muted'}`}>
              {t.charAt(0).toUpperCase() + t.slice(1)}
            </button>
          ))}
        </div>
        {list.isLoading && <p className="p-xl text-text-muted">Loading drivers…</p>}
        {list.error && <p className="p-xl text-warning-text">{(list.error as Error).message}</p>}
        {list.data?.length === 0 && <p className="p-xl text-text-muted">No drivers here.</p>}
        <ul className="min-h-0 flex-1 overflow-auto">
          {list.data?.map((d) => (
            <li key={d.driver_id}>
              <button onClick={() => selectDriver(d.driver_id)} data-testid="driver-row"
                className={`block w-full border-b border-border px-lg py-md text-left hover:bg-canvas ${driver === d.driver_id ? 'bg-canvas' : ''}`}>
                <span className="block font-bold">{d.name}</span>
                <span className="text-sm text-text-muted">{d.submitted_at ? `submitted ${ago(d.submitted_at)}` : d.status}</span>
              </button>
            </li>
          ))}
        </ul>
      </aside>
      {driver ? <Review driverId={driver} staff={staff} /> : (
        <p className="p-xl text-text-muted">Choose a driver to review their documents.</p>
      )}
    </main>
  )
}

export function Review({ driverId, staff }: { driverId: string; staff: Staff }) {
  const qc = useQueryClient()
  const c = useQuery({ queryKey: ['verification', driverId], queryFn: () => api.verification(driverId) })
  const [reason, setReason] = useState('')
  const [shown, setShown] = useState<Record<string, { url: string; content_type: string }>>({})
  const [cnic, setCnic] = useState<string | null>(null)
  const [code, setCode] = useState('')
  const canReview = REVIEW_ROLES.includes(staff.role)
  const reveal = useMutation({
    mutationFn: (doc: VerificationDoc) => api.revealDocument(driverId, doc.id, reason),
    onSuccess: (d, doc) => setShown((s) => ({ ...s, [doc.id]: d })),
  })
  const revealCnic = useMutation({ mutationFn: () => api.revealCnic(driverId, reason), onSuccess: (d) => setCnic(d.cnic_number) })
  const decide = useMutation({
    mutationFn: (approve: boolean) => api.decide(driverId, approve ? 'approve' : 'reject', approve ? undefined : code),
    onSuccess: () => { qc.invalidateQueries({ queryKey: ['verifications'] }); qc.invalidateQueries({ queryKey: ['verification', driverId] }) },
  })
  if (c.isLoading) return <p className="p-xl text-text-muted">Loading…</p>
  if (c.error || !c.data) return <p className="p-xl text-warning-text">{(c.error as Error)?.message}</p>
  const v = c.data
  const reasonOk = reason.trim().length >= 3
  const err = (reveal.error ?? revealCnic.error ?? decide.error) as Error | null

  return (
    <section className="grid min-h-0 grid-cols-[320px_1fr] overflow-auto" aria-label="Verification review">
      <div className="border-r border-border p-xl">
        <p className="text-xs font-bold text-text-muted">{v.status.toUpperCase()}</p>
        <h2 className="mb-lg text-2xl font-extrabold">{v.name}</h2>
        <dl className="mb-xl grid grid-cols-[auto_1fr] gap-x-lg gap-y-xs text-sm">
          <dt className="text-text-muted">CNIC</dt><dd className="font-bold">{cnic ?? v.fields.cnic_number ?? '—'}</dd>
          <dt className="text-text-muted">Licence</dt><dd>{v.fields.licence_number ?? '—'}</dd>
          <dt className="text-text-muted">Vehicle</dt>
          <dd>{v.fields.vehicle ? `${v.fields.vehicle.colour ?? ''} ${v.fields.vehicle.make_model} · ${v.fields.vehicle.plate} · ${v.fields.vehicle.seats} seats` : '—'}</dd>
          {v.reviewed_by && (<><dt className="text-text-muted">Reviewed</dt><dd>{v.reviewed_by}{v.reviewed_at ? ` · ${ago(v.reviewed_at)}` : ''}</dd></>)}
          {v.rejection_code && (<><dt className="text-text-muted">Rejected</dt><dd>{v.rejection_reasons[v.rejection_code]}</dd></>)}
        </dl>
        {canReview ? (
          <>
            <label className="mb-xs block text-sm font-bold" htmlFor="reveal-reason">Reason for viewing (audit log)</label>
            <input id="reveal-reason" value={reason} onChange={(e) => setReason(e.target.value)} placeholder="e.g. Verifying identity"
              className="mb-sm w-full rounded-inner border border-border bg-canvas px-md py-sm" />
            {!cnic && v.fields.cnic_number && (
              <button disabled={!reasonOk || revealCnic.isPending} onClick={() => revealCnic.mutate()}
                className="mb-xl rounded-button border border-border px-lg py-sm text-sm font-bold disabled:opacity-50">Reveal CNIC number</button>
            )}
            {v.status === 'pending' && (
              <div className="space-y-sm">
                <button disabled={decide.isPending} onClick={() => decide.mutate(true)}
                  className="w-full rounded-button bg-primary py-md font-bold text-on-primary disabled:opacity-50">Approve</button>
                <select aria-label="Rejection reason" value={code} onChange={(e) => setCode(e.target.value)}
                  className="w-full rounded-inner border border-border bg-canvas px-md py-sm">
                  <option value="">Choose a rejection reason…</option>
                  {Object.entries(v.rejection_reasons).map(([k, label]) => <option key={k} value={k}>{label}</option>)}
                </select>
                <button disabled={!code || decide.isPending} onClick={() => decide.mutate(false)}
                  className="w-full rounded-button border border-border py-md font-bold disabled:opacity-50">Reject</button>
              </div>
            )}
          </>
        ) : (
          <p className="text-sm text-text-muted">Only a safety officer can view scans and decide.</p>
        )}
        {err && <p className="mt-sm text-sm text-warning-text">{err.message}</p>}
      </div>
      <div className="grid content-start gap-lg p-xl md:grid-cols-2">
        {v.documents.length === 0 && <p className="text-text-muted">No documents submitted.</p>}
        {v.documents.map((d) => (
          <figure key={d.id} className="rounded-card border border-border bg-card p-md">
            <figcaption className="mb-sm flex justify-between text-sm">
              <span className="font-bold">{d.label}</span>
              <span className="text-text-muted">{Math.round(d.size_bytes / 1024)} KB</span>
            </figcaption>
            {shown[d.id] ? (
              shown[d.id].content_type === 'application/pdf'
                ? <a href={shown[d.id].url} target="_blank" rel="noreferrer" className="font-bold text-primary">Open PDF</a>
                : <img src={shown[d.id].url} alt={d.label} className="w-full rounded-inner" />
            ) : (
              <button disabled={!canReview || !reasonOk || reveal.isPending} onClick={() => reveal.mutate(d)}
                className="grid h-40 w-full place-items-center rounded-inner border border-dashed border-border text-sm text-text-muted disabled:opacity-60">
                {canReview ? (reasonOk ? 'Show scan (audited)' : 'Enter a reason to view') : 'Hidden'}
              </button>
            )}
          </figure>
        ))}
      </div>
    </section>
  )
}
