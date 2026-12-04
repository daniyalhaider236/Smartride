# ADR-0004: Web Admin & Operations Dispatcher Framework

- **Status:** ACCEPTED
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** N/A

---

## 1. Context and Problem Statement
SmartRide requires a central operations and dispatcher web dashboard for:
1. University campus transport administrators to review driver CNIC/license verification documents.
2. Real-time fleet tracking across active commute corridors in Lahore.
3. Incident management: reviewing SOS alarms and route deviation anomalies.
4. Avoiding commercial map API billing limits on the admin dashboard.

## 2. Decision Outcome
**Chosen Architecture: Vite + React 18/19 SPA + MapLibre GL JS + Tailwind CSS**

### 2.1 Core Framework & Tooling
- **Build Tool:** Vite + TypeScript.
- **Frontend Framework:** React 18/19 SPA.
- **Styling & UI Components:** Tailwind CSS with shadcn/ui (Radix UI primitives). 100% compliant with design tokens from `design-system/tokens.json` (zero arbitrary hex/px).
- **Server State & Data Fetching:** `@tanstack/react-query` with automatic cache invalidation.
- **Client State:** Zustand for modal states, map filters, and UI toggles.

### 2.2 Open-Source Geospatial Map Engine (Delta D1)
- **Map Library:** **MapLibre GL JS** via `react-map-gl/maplibre`.
- **Tile Source:** OpenStreetMap vector tiles hosted via OpenMapTiles / Stadia / self-hosted style JSON.
- **Rationale:** Replacing Mapbox GL JS eliminates per-Monthly-Active-User (MAU) billing traps and commercial token limits, ensuring the university deployment remains zero-cost and permanent.

### 2.3 Dispatcher Safety Console & Alert Queue (Delta D22)
- **Alert Queue:** Real-time incoming anomalies and SOS events are rendered in a persistent table with formal state transitions:
  `NEW` $\longrightarrow$ `ACKNOWLEDGED` $\longrightarrow$ `INVESTIGATING` $\longrightarrow$ `RESOLVED`.
- **Sensitive Data Access Audit (Delta D9, D22):** Any dispatcher click to reveal a commuter’s CNIC scan, photo, or phone number issues a logged write to the PostgreSQL `sensitive_access_log` table.

### 2.4 Implementation Phasing (Delta D8)
To protect the critical engineering path (mobile app + core matching engine + telemetry), the Web Admin Dashboard is formally phased after the mobile core (scheduled for March 2027 in the WBS).

## 3. Consequences
- **Positive:** Zero commercial map API license fees; fast bundle loading via Vite; complete isolation of admin console from mobile client logic.
- **Negative:** Self-managed vector tile styles require initial styling setup in Epic 4.
