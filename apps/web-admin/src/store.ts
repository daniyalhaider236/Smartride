import { create } from 'zustand'

import type { AlertStatus } from './api'

export type View = 'incidents' | 'verifications' | 'fares'

// UI state only (ADR-0004: Zustand for selection and filters; server data lives in react-query).
interface ConsoleState {
  view: View
  setView: (v: View) => void
  driver: string | null
  selectDriver: (id: string | null) => void
  selected: string | null
  filter: AlertStatus | 'OPEN'
  select: (id: string | null) => void
  setFilter: (f: AlertStatus | 'OPEN') => void
}

export const useConsole = create<ConsoleState>((set) => ({
  view: 'incidents',
  setView: (view) => set({ view }),
  driver: null,
  selectDriver: (driver) => set({ driver }),
  selected: null,
  filter: 'OPEN',
  select: (selected) => set({ selected }),
  setFilter: (filter) => set({ filter, selected: null }),
}))
