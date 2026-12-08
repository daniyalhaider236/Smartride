import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { render, screen, waitFor } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import type { ReactNode } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { Staff, VerificationCase } from '../api'
import { Review } from '../components/Verifications'

const staff = (role: string): Staff => ({ id: 's1', email: 'x@y.test', display_name: 'Test', role })
const vcase = (over: Partial<VerificationCase> = {}): VerificationCase => ({
  driver_id: 'd1', name: 'Bilal Ahmed', status: 'pending', submitted_at: new Date().toISOString(),
  fields: { cnic_number: '35202-*******-1', licence_number: 'LHR-12345',
    vehicle: { make_model: 'Suzuki Cultus', colour: 'White', plate: 'LEA-1', seats: 4 } },
  documents: [{ id: 'doc1', kind: 'cnic_front', label: 'CNIC (front)', size_bytes: 41_000, content_type: 'image/jpeg' }],
  reviewed_at: null, reviewed_by: null, rejection_code: null,
  rejection_reasons: { CNIC_EXPIRED: 'CNIC expired', VEHICLE_MISMATCH: 'Vehicle model mismatch', LICENCE_BLURRY: 'Blurry licence scan' },
  ...over,
})

function wrap(ui: ReactNode) {
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } })
  return render(<QueryClientProvider client={qc}>{ui}</QueryClientProvider>)
}

function route(calls: string[]) {
  return vi.spyOn(globalThis, 'fetch').mockImplementation(async (input, init) => {
    const url = String(input)
    calls.push(`${init?.method ?? 'GET'} ${url} ${init?.body ?? ''}`)
    let data: unknown = vcase()
    if (url.endsWith('/reveal')) data = { url: '/api/v1/storage/tok', content_type: 'image/jpeg', expires_in_s: 900 }
    if (url.endsWith('/reveal-cnic')) data = { cnic_number: '35202-1234567-1' }
    if (url.endsWith('/approve')) data = vcase({ status: 'approved' })
    return new Response(JSON.stringify({ success: true, data }), { status: 200 })
  })
}

afterEach(() => vi.restoreAllMocks())

describe('driver verification review (FR02)', () => {
  it('shows fields beside hidden scans; a scan and the CNIC appear only after an audited reveal', async () => {
    const calls: string[] = []
    route(calls)
    wrap(<Review driverId="d1" staff={staff('safety_officer')} />)
    expect(await screen.findByText('35202-*******-1')).toBeInTheDocument()
    expect(screen.getByText(/Suzuki Cultus · LEA-1/)).toBeInTheDocument()
    expect(screen.queryByRole('img')).toBeNull()
    expect(screen.getByRole('button', { name: 'Enter a reason to view' })).toBeDisabled()
    await userEvent.type(screen.getByLabelText(/Reason for viewing/), 'Verifying identity')
    await userEvent.click(screen.getByRole('button', { name: 'Show scan (audited)' }))
    expect(await screen.findByRole('img', { name: 'CNIC (front)' })).toHaveAttribute('src', '/api/v1/storage/tok')
    expect(calls.some((c) => c.includes('POST /api/v1/admin/verifications/d1/documents/doc1/reveal') && c.includes('Verifying identity'))).toBe(true)
    await userEvent.click(screen.getByRole('button', { name: 'Reveal CNIC number' }))
    expect(await screen.findByText('35202-1234567-1')).toBeInTheDocument()
  })

  it('approves, and rejecting needs a canned reason', async () => {
    const calls: string[] = []
    route(calls)
    wrap(<Review driverId="d1" staff={staff('safety_officer')} />)
    const reject = await screen.findByRole('button', { name: 'Reject' })
    expect(reject).toBeDisabled()
    await userEvent.selectOptions(screen.getByLabelText('Rejection reason'), 'LICENCE_BLURRY')
    expect(reject).toBeEnabled()
    await userEvent.click(screen.getByRole('button', { name: 'Approve' }))
    await waitFor(() => expect(calls.some((c) => c.startsWith('POST /api/v1/admin/verifications/d1/approve'))).toBe(true))
  })

  it('dispatchers see the case but cannot view scans or decide', async () => {
    route([])
    wrap(<Review driverId="d1" staff={staff('dispatcher')} />)
    expect(await screen.findByText(/Only a safety officer can view scans/)).toBeInTheDocument()
    expect(screen.queryByRole('button', { name: 'Approve' })).toBeNull()
    expect(screen.getByRole('button', { name: 'Hidden' })).toBeDisabled()
  })
})
