// Dispatcher console API client (Task-4.8). Same-origin requests carry the HTTP-only staff cookie; the app never
// sees or stores the token itself.

export type AlertStatus = 'NEW' | 'ACKNOWLEDGED' | 'INVESTIGATING' | 'RESOLVED'

export interface HistoryEntry { from: AlertStatus; to: AlertStatus; by: string; at: string; note: string | null }

export interface Alert {
  id: string
  type: 'SOS' | 'DEVIATION_ANOMALY' | 'UNSCHEDULED_STOP'
  status: AlertStatus
  created_at: string
  location: { lat: number; lng: number } | null
  reporter: string | null
  trip_id: string | null
  trip_status: string | null
  escalated: boolean
  summary: string
  history: HistoryEntry[]
  can_reveal_phone: boolean
}

export interface FleetTrip {
  trip_id: string
  leg: string
  driver: string
  riders: number
  onboard: number
  open_alerts: number
  position: { lat: number; lng: number; at: string; speed_mps: number | null } | null
}

export type VerificationStatus = 'pending' | 'approved' | 'rejected'

export interface VerificationRow { driver_id: string; name: string; status: VerificationStatus; submitted_at: string | null }

export interface VerificationDoc { id: string; kind: string; label: string; size_bytes: number; content_type: string }

export interface VerificationCase {
  driver_id: string
  name: string
  status: VerificationStatus | 'unverified'
  submitted_at: string | null
  fields: {
    cnic_number: string | null
    licence_number: string | null
    vehicle: { make_model: string; colour: string | null; plate: string; seats: number } | null
  }
  documents: VerificationDoc[]
  reviewed_at: string | null
  reviewed_by: string | null
  rejection_code: string | null
  rejection_reasons: Record<string, string>
}

export interface FareBid {
  by: 'rider' | 'driver'
  action: 'offer' | 'counter' | 'accept' | 'reject' | 'baseline'
  amount_pkr: number | null
  deviation_pct: number | null
  flagged: boolean
  at: string
}

export interface FareAudit {
  id: string; rider: string; driver: string; created_at: string
  status: 'open' | 'agreed' | 'rejected'; flagged: boolean; distance_km: number
  fuel_cost_pkr: number; market_fair_pkr: number; fair_low_pkr: number; fair_high_pkr: number
  agreed_pkr: number | null; bids: FareBid[]
}

export interface Staff { id: string; email: string; display_name: string; role: string }

export class ApiError extends Error {
  constructor(public code: string, message: string, public status: number) { super(message) }
}

async function call<T>(path: string, init?: RequestInit): Promise<T> {
  const r = await fetch(`/api/v1/admin${path}`, {
    credentials: 'same-origin',
    headers: { 'Content-Type': 'application/json' },
    ...init,
  })
  const body = await r.json().catch(() => null)
  if (!r.ok || !body?.success) {
    const e = body?.error
    throw new ApiError(e?.code ?? 'NETWORK', e?.message ?? 'Could not reach SmartRide.', r.status)
  }
  return body.data as T
}

export const api = {
  me: () => call<Staff>('/me'),
  login: (email: string, password: string) =>
    call<Staff>('/auth/login', { method: 'POST', body: JSON.stringify({ email, password }) }),
  logout: () => call<null>('/auth/logout', { method: 'POST' }),
  alerts: (status?: AlertStatus) => call<Alert[]>(`/alerts${status ? `?status=${status}` : ''}`),
  transition: (id: string, to: AlertStatus, note?: string) =>
    call<Alert>(`/alerts/${id}/transition`, { method: 'POST', body: JSON.stringify({ to, note: note || null }) }),
  revealPhone: (id: string, reason: string) =>
    call<{ phone_e164: string; name: string }>(`/alerts/${id}/reveal-phone`, {
      method: 'POST', body: JSON.stringify({ reason }),
    }),
  fleet: () => call<FleetTrip[]>('/fleet'),
  // Driver verification (Task-2.2, FR02-02/03): scans and the CNIC number come only from audited reveals.
  verifications: (status: VerificationStatus) => call<VerificationRow[]>(`/verifications?status=${status}`),
  verification: (driverId: string) => call<VerificationCase>(`/verifications/${driverId}`),
  revealDocument: (driverId: string, docId: string, reason: string) =>
    call<{ url: string; content_type: string; expires_in_s: number }>(
      `/verifications/${driverId}/documents/${docId}/reveal`, { method: 'POST', body: JSON.stringify({ reason }) }),
  revealCnic: (driverId: string, reason: string) =>
    call<{ cnic_number: string }>(`/verifications/${driverId}/reveal-cnic`, {
      method: 'POST', body: JSON.stringify({ reason }),
    }),
  decide: (driverId: string, decision: 'approve' | 'reject', rejectionCode?: string) =>
    call<VerificationCase>(`/verifications/${driverId}/${decision}`, {
      method: 'POST', body: JSON.stringify({ rejection_code: rejectionCode ?? null }),
    }),
  // Fare audit (Task-2.6; FR09-02, genesis Q1.11): every bid with its deviation from the baseline.
  fares: (flaggedOnly: boolean) => call<FareAudit[]>(`/fares?flagged=${flaggedOnly}`),
}

export const NEXT: Partial<Record<AlertStatus, AlertStatus>> = {
  NEW: 'ACKNOWLEDGED', ACKNOWLEDGED: 'INVESTIGATING', INVESTIGATING: 'RESOLVED',
}

export const TYPE_LABEL: Record<Alert['type'], string> = {
  SOS: 'SOS', DEVIATION_ANOMALY: 'Route deviation', UNSCHEDULED_STOP: 'Unscheduled stop',
}
