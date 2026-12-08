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
}

export const NEXT: Partial<Record<AlertStatus, AlertStatus>> = {
  NEW: 'ACKNOWLEDGED', ACKNOWLEDGED: 'INVESTIGATING', INVESTIGATING: 'RESOLVED',
}

export const TYPE_LABEL: Record<Alert['type'], string> = {
  SOS: 'SOS', DEVIATION_ANOMALY: 'Route deviation', UNSCHEDULED_STOP: 'Unscheduled stop',
}
