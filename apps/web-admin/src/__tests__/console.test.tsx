import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { render, screen, waitFor } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import type { ReactNode } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { Alert, Staff } from '../api'
import AlertPanel from '../components/AlertPanel'
import AlertQueue from '../components/AlertQueue'
import Login from '../components/Login'
import { useConsole } from '../store'

const alert = (over: Partial<Alert> = {}): Alert => ({
  id: 'a1', type: 'SOS', status: 'NEW', created_at: new Date().toISOString(), location: { lat: 31.45, lng: 74.35 },
  reporter: 'Ayesha', trip_id: null, trip_status: null, escalated: false, summary: 'SOS raised by the rider',
  history: [], can_reveal_phone: true, ...over,
})
const staff = (role: string): Staff => ({ id: 's1', email: 'x@y.test', display_name: 'Test', role })

function wrap(ui: ReactNode) {
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } })
  return render(<QueryClientProvider client={qc}>{ui}</QueryClientProvider>)
}

function mockFetch(handler: (url: string, init?: RequestInit) => unknown) {
  return vi.spyOn(globalThis, 'fetch').mockImplementation(async (input, init) => {
    const body = handler(String(input), init)
    return new Response(JSON.stringify(body), { status: (body as { status?: number }).status ?? 200 })
  })
}

beforeEach(() => {
  useConsole.setState({ selected: null, filter: 'OPEN' })
  // jsdom has no layout: give the virtualised list a real-looking viewport so it renders rows.
  vi.spyOn(HTMLElement.prototype, 'offsetHeight', 'get').mockReturnValue(800)
  vi.spyOn(HTMLElement.prototype, 'offsetWidth', 'get').mockReturnValue(440)
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockReturnValue(
    { x: 0, y: 0, top: 0, left: 0, right: 440, bottom: 800, width: 440, height: 800, toJSON: () => ({}) } as DOMRect)
  vi.stubGlobal('ResizeObserver', class { observe() {} unobserve() {} disconnect() {} })
})
afterEach(() => vi.restoreAllMocks())

describe('alert queue', () => {
  it('lists alerts, marks escalated ones, and filters by status', async () => {
    wrap(<AlertQueue alerts={[alert(), alert({ id: 'a2', type: 'DEVIATION_ANOMALY', reporter: null, escalated: true,
      summary: 'outside the 300 m corridor for 60 s' })]} loading={false} error={null} />)
    expect(await screen.findAllByTestId('alert-row')).toHaveLength(2)
    expect(screen.getByText('ESCALATED')).toBeInTheDocument()
    expect(screen.getByText(/Route deviation/)).toBeInTheDocument()
    await userEvent.click(screen.getByRole('tab', { name: 'Resolved' }))
    expect(useConsole.getState().filter).toBe('RESOLVED')
    await userEvent.click(screen.getAllByTestId('alert-row')[0])
    expect(useConsole.getState().selected).toBe('a1')
  })
})

describe('alert panel', () => {
  it('moves NEW to ACKNOWLEDGED with one button', async () => {
    const calls: string[] = []
    mockFetch((url, init) => { calls.push(`${init?.method} ${url} ${init?.body}`); return { success: true, data: alert({ status: 'ACKNOWLEDGED' }) } })
    wrap(<AlertPanel alert={alert()} staff={staff('dispatcher')} onClose={() => {}} />)
    await userEvent.click(screen.getByRole('button', { name: 'Acknowledge' }))
    await waitFor(() => expect(calls[0]).toContain('POST /api/v1/admin/alerts/a1/transition'))
    expect(calls[0]).toContain('"to":"ACKNOWLEDGED"')
  })

  it('needs a note before resolving', async () => {
    wrap(<AlertPanel alert={alert({ status: 'INVESTIGATING' })} staff={staff('dispatcher')} onClose={() => {}} />)
    const resolve = screen.getByRole('button', { name: 'Resolve' })
    expect(resolve).toBeDisabled()
    await userEvent.type(screen.getByPlaceholderText(/What happened/), 'Rider is safe')
    expect(resolve).toBeEnabled()
  })

  it('dispatchers cannot reveal phone numbers; safety officers can, with a reason', async () => {
    const { unmount } = wrap(<AlertPanel alert={alert()} staff={staff('dispatcher')} onClose={() => {}} />)
    expect(screen.getByText(/Only a safety officer/)).toBeInTheDocument()
    unmount()
    mockFetch(() => ({ success: true, data: { phone_e164: '+923001234567', name: 'Ayesha' } }))
    wrap(<AlertPanel alert={alert()} staff={staff('safety_officer')} onClose={() => {}} />)
    const btn = screen.getByRole('button', { name: 'Reveal (audited)' })
    expect(btn).toBeDisabled()
    await userEvent.type(screen.getByPlaceholderText(/Reason/), 'Call back after SOS')
    await userEvent.click(btn)
    expect(await screen.findByText('+923001234567')).toBeInTheDocument()
  })
})

describe('login', () => {
  it('shows the server message on a wrong password', async () => {
    mockFetch(() => ({ status: 401, success: false, error: { code: 'UNAUTHENTICATED',
      message: 'Email or password is not correct, or the account is locked.' } }))
    wrap(<Login />)
    await userEvent.type(screen.getByLabelText('Email'), 'a@b.test')
    await userEvent.type(screen.getByLabelText('Password'), 'nope')
    await userEvent.click(screen.getByRole('button', { name: 'Sign in' }))
    expect(await screen.findByRole('alert')).toHaveTextContent('Email or password is not correct')
  })
})
