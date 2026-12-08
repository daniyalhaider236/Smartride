import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import type { ReactNode } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { FareAudit } from '../api'
import FareAuditView from '../components/FareAudit'

const fare: FareAudit = {
  id: 'f1', rider: 'Ayesha', driver: 'Bilal', created_at: new Date().toISOString(), status: 'agreed', flagged: true,
  distance_km: 14.2, fuel_cost_pkr: 250, market_fair_pkr: 330, fair_low_pkr: 290, fair_high_pkr: 370, agreed_pkr: 350,
  bids: [
    { by: 'rider', action: 'offer', amount_pkr: 462, deviation_pct: 40, flagged: true, at: '2026-12-12T17:00:00Z' },
    { by: 'driver', action: 'counter', amount_pkr: 350, deviation_pct: 6.1, flagged: false, at: '2026-12-12T17:05:00Z' },
    { by: 'rider', action: 'accept', amount_pkr: 350, deviation_pct: 6.1, flagged: false, at: '2026-12-12T17:06:00Z' },
  ],
}

function wrap(ui: ReactNode) {
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } })
  return render(<QueryClientProvider client={qc}>{ui}</QueryClientProvider>)
}

afterEach(() => vi.restoreAllMocks())

describe('fare audit (FR09-02, Q1.11)', () => {
  it('lists flagged sessions with every bid and its deviation; the filter can show all', async () => {
    const urls: string[] = []
    vi.spyOn(globalThis, 'fetch').mockImplementation(async (input) => {
      urls.push(String(input))
      return new Response(JSON.stringify({ success: true, data: [fare] }), { status: 200 })
    })
    wrap(<FareAuditView />)
    const row = await screen.findByTestId('fare-row')
    expect(within(row).getByText('Flagged')).toBeInTheDocument()
    expect(within(row).getByText(/fair PKR 330 \(range 290–370\)/)).toBeInTheDocument()
    expect(within(row).getByText('+40% ⚑')).toBeInTheDocument()
    expect(within(row).getByText('countered')).toBeInTheDocument()
    expect(urls[0]).toBe('/api/v1/admin/fares?flagged=true')
    await userEvent.click(screen.getByLabelText('Flagged only'))
    await waitFor(() => expect(urls).toContain('/api/v1/admin/fares?flagged=false'))
  })
})
