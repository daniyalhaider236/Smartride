# 🌐 Domain 01: Frontend & Web (Admin / Dispatcher Portal) Genesis Interview

> **HEISENBERG OS GENESIS SUITE — ARCHITECTURAL SPECIFICATIONS**  
> **Target Surface:** Web Admin Portal, Operational Dispatcher & Anomaly Monitoring Console  
> **Downstream Decision Records:** `ADR-0004` (Admin Web Framework), `FDR-0001` (Dashboard Data Architecture)  
> **Status:** REVISED BY ARCHITECT (see `00-architect-recommendations.md`) — PENDING HUMAN APPROVAL

> **⟳ Architect phasing note (D8):** The dispatcher portal is a **secondary surface**. Sequence it **after** the core mobile + backend loop (recurring rides → matching → GA carpool → live tracking → anomaly), matching the roadmap (Admin dashboard ≈ March 2027). Do not let this second frontend starve the critical path.

---

### Questions & Synthesized Engineering Decisions

#### 1. Scope & Primary Role of the Web Portal
*What is the explicit role of the Web Portal in SmartRide?*
- **Selected Decision:** **Option A: Full-featured Admin & Operations Portal.**
- **Rationale & Specification:** In university and recurring commute operations, safety and reliability require human oversight. The portal will serve as the Mission Control Center: 1) Verifying driver credentials (CNIC, driving license, vehicle inspection); 2) Managing recurring subscription pools and university shuttle partnerships; 3) Monitoring real-time vehicle fleets on an interactive map; 4) Triaging real-time route deviation anomalies and emergency SOS alerts; 5) Auditing fare negotiations and payment settlements.

#### 2. Framework & Runtime Selection
*Which web framework will be used to build the Admin / Dispatcher interface?*
- **Selected Decision:** **Option B: Vite + React 18/19 SPA with TypeScript.**
- **Rationale & Specification:** Admin portals are authenticated, dynamic, single-page command centers that do not benefit from Search Engine Optimization (SEO) or Server-Side Rendering (SSR) overhead. Vite provides instantaneous HMR, tiny build bundles, strict TypeScript compilation, and direct, persistent WebSocket integration with FastAPI without Node.js server overhead.
- **⟳ R2 (D21):** Pin **React 19** exactly (drop the "18/19" range) so the lockfile and generated OpenAPI client target a single major version.

#### 3. Real-Time Geospatial Map Rendering Engine
*How will the live vehicle positions, routes, and deviations be visualized on the Web Map?*
- **Selected Decision:** **Option A: MapLibre GL JS / `react-map-gl/maplibre` (with free OpenStreetMap / Protomaps / MapTiler vector tiles).**
- **Rationale & Specification:** High-frequency vehicle updates (1 ping/sec per active vehicle) cause severe DOM thrashing on traditional Leaflet tile layers. MapLibre GL JS leverages client-side WebGL rendering, enabling smooth 60fps marker rotation, dynamic polyline buffer rendering for anomaly detection corridors, and custom dark-canvas vector styling.
- **⟳ Architect revision (D1):** Chosen **MapLibre GL JS** over Mapbox GL JS. Mapbox v2+ is proprietary with per-MAU billing and telemetry; MapLibre is the API-compatible open fork — free and self-hostable, which is materially better for an FYP budget and post-graduation maintenance. If university-provided Mapbox credits exist, Mapbox remains a drop-in fallback.

#### 4. Real-Time Telemetry & Socket Protocol
*How should real-time driver coordinates and route anomalies stream to the dispatcher browser?*
- **Selected Decision:** **Option A: Native WebSockets connected to FastAPI gateway with Redis Pub/Sub backend.**
- **Rationale & Specification:** Bi-directional WebSockets allow dispatchers to push commands (e.g. trigger driver check, reassign carpool) and receive streaming telemetry with sub-50ms latency. Redis Pub/Sub acts as the distribution bus across worker processes.

#### 5. State Management & Server Synchronization
*How will client-side state (active rides, incoming anomalies, driver approval queues) be managed?*
- **Selected Decision:** **Option A: TanStack Query (React Query) for server cache + Zustand for local UI state.**
- **Rationale & Specification:** Strict separation of concerns: TanStack Query handles server cache, optimistic updates, and automatic background refetching; Zustand manages ephemeral UI state (selected vehicle, map filter toggles, audio alert mutes) with zero boilerplate and minimal bundle size.

#### 6. UI Component Library & CSS Architecture
*What design system primitive library will govern the web admin interface?*
- **Selected Decision:** **Option A: Tailwind CSS + shadcn/ui (Radix UI primitives).**
- **Rationale & Specification:** Perfectly aligns with Heisenberg's **Picasso** token engine. Radix UI provides unstyled, accessible keyboard-navigable primitives (dialogs, dropdowns, tooltips), while Tailwind CSS enforces mathematical design tokens (`tokens.json`) with zero arbitrary CSS and zero vendor lock-in.

#### 7. Admin Authentication & Role-Based Access Control (RBAC)
*How will admin and operator authentication be structured?*
- **Selected Decision:** **Option B: JWT with HTTP-only Secure Cookies issued directly by FastAPI backend with RBAC.**
- **Rationale & Specification:** Eliminates third-party auth dependencies for internal administration. FastAPI issues cryptographic JWTs carrying user claims (`role: super_admin | dispatcher | safety_officer`). Stored in `SameSite=Strict`, `HttpOnly` cookies to make the portal immune to Cross-Site Scripting (XSS) token theft.

#### 8. Live Route Anomaly Alerting & Audio/Visual Signifiers
*When the Anomaly Detection model flags a route deviation or unauthorized stop (>95% confidence), how is the dispatcher notified?*
- **Selected Decision:** **Option A: Persistent pulsing red banner + distinct audio beacon + auto-focusing map viewport.**
- **Rationale & Specification:** Human lives and commuter safety depend on rapid triage. When a spatial anomaly event arrives via WebSocket, the dashboard flashes an urgent red banner with vehicle ID, plays an unobtrusive audio signifier (with dispatcher mute toggle), and centers the map camera on the vehicle with its pre-planned route and deviation vector highlighted.
- **⟳ R2 (D22 + D16):** The banner is backed by a **persistent anomaly alert queue** (list with `new → acknowledged → resolved` states, filterable by severity) sourced from the Postgres-persisted safety events — never from fire-and-forget Pub/Sub alone. Alerts survive page reloads and provide an auditable triage history for the defense.

#### 9. Driver Document Verification & Onboarding Workflow
*How will the admin review and approve driver credentials (CNIC, driving license, vehicle fitness)?*
- **Selected Decision:** **Option A: Dedicated side-by-side review interface with high-res document viewer and macro rejection actions.**
- **Rationale & Specification:** Left pane displays driver-submitted form fields; right pane displays high-res scans with pan/zoom/rotate. 1-click approval buttons and canned rejection reasons ("CNIC expired", "Vehicle model mismatch", "Blurry license scan") ensure fast, auditable turnaround.

#### 10. Subscription Management & Recurring Route Visualization
*How should weekly/monthly recurring commuter subscriptions be visualized in the admin UI?*
- **Selected Decision:** **Option A: Interactive Timeline / Gantt Schedule overlaid with recurring trips.**
- **Rationale & Specification:** Commuter subscriptions are time-windowed resources. A timeline visualization shows driver capacity bands (e.g. 07:30–08:30 AM) with grouped passenger slots, immediately revealing unfulfilled demand corridors and underutilized vehicles.
- **⟳ R2 (D22, aligns D8):** Build a **list-first capacity view** (sortable table: corridor, time band, seats filled/total, waitlist count) as the v1 deliverable; the full Gantt/timeline is **deferred** to a later polish phase. A virtualized list delivers 90% of the operational insight at ~20% of the build cost.

#### 11. Bidding & Fare Negotiation Monitoring
*Do admins need visibility into the live inDrive-style fare negotiations?*
- **Selected Decision:** **Option A: Live audit view showing rider offers, driver counter-offers, and deviation from Market-Fair baseline.**
- **Rationale & Specification:** Allows operations to detect algorithmic anomalies, predatory pricing, or driver cartels. Bids deviating by $> 30\%$ from the calculated fuel-index baseline are automatically flagged for review.

#### 12. University & Campus Route Clustering Visualization
*How should carpool clusters generated by the DEAP Genetic Algorithm be shown to dispatchers?*
- **Selected Decision:** **Option A: Clustered map overlay showing pick-up points, drop-off sequence, detour path, and vehicle capacity utilization percentage.**
- **Rationale & Specification:** Visual verification of the GA optimization. Dispatchers can inspect any carpool group to see pickup order ($P_1 \to P_2 \to P_3$), cumulative detour distance, and gender constraint status before assignments lock.

#### 13. High-Density Data Tables & Filtering Capabilities
*What capabilities are required for user and ride data tables?*
- **Selected Decision:** **Option A: TanStack Table (headless) with column sorting, fuzzy search, multi-filter, and CSV/Excel export.**
- **Rationale & Specification:** Headless architecture styled via Tailwind. Enables dispatchers to filter 1,000+ commuters by Campus ("COMSATS Lahore"), Sector ("Wapda Town"), Gender Preference, Subscription Status, and Punctuality Score.

#### 14. Performance & Table Virtualization
*If the platform logs 50,000+ trip coordinates or telemetry records, how will rendering lag be prevented?*
- **Selected Decision:** **Option A: Virtualized DOM rendering using `@tanstack/react-virtual` for rows and WebGL for map points.**
- **Rationale & Specification:** Only visible rows ($\sim 20$ elements) are mounted in the browser DOM, keeping RAM consumption under 60MB and rendering at 60fps regardless of table size.

#### 15. Form Management & Validation Seams
*How will complex multi-step forms (manual ride dispatch, policy changes, fare rate adjustment) be validated?*
- **Selected Decision:** **Option A: React Hook Form + Zod schemas generated from the FastAPI OpenAPI spec (Escher compliance).**
- **Rationale & Specification:** Strict adherence to Heisenberg's **Escher** skill. Zod validates forms on the client using the exact same constraints (regex, min/max ranges, enums) defined in backend Pydantic models, eliminating validation drift.
- **⟳ Architect revision (D6):** Do **not** hand-mirror Zod to Pydantic. Treat the **FastAPI OpenAPI spec as the single source of truth**: generate TypeScript types/client via `openapi-typescript` and derive Zod validators from it. This makes "no validation drift" a *mechanical* guarantee rather than a manual discipline.

#### 16. Dark Mode & Aesthetic Archetype
*Which Picasso visual archetype should govern the Web Portal?*
- **Selected Decision:** **Option A: Ethereal Glass / Luxury Tech command center feel.**
- **Rationale & Specification:** Deep OLED canvas (`#050505`), hairline borders (`white/10`), emerald green accents (`#00E599` for active/healthy), and double-bezel cards (`backdrop-blur-2xl`). Provides an elite, high-tech command center aesthetic for the FYP defense demonstration.

#### 17. Security, Session Expiry & Audit Logging
*How will admin activity (driver approval, manual override, user bans) be tracked for accountability?*
- **Selected Decision:** **Option A: Immutable Admin Action Log in PostgreSQL.**
- **Rationale & Specification:** Every administrative action generates an audit record (`admin_id`, `action_type`, `target_entity_id`, `payload_diff`, `ip_address`, `timestamp`). Sessions expire after 60 minutes of inactivity.
- **⟳ R2 (D22, operationalizes D9):** Add a dedicated **`sensitive_access_log`** table: every admin *read* of gender or CNIC data (not just mutations) is logged (`admin_id`, `record_type`, `record_id`, `purpose`, `timestamp`). Document-viewer URLs are the 15-minute pre-signed kind, and each open writes a log row.

#### 18. Testing & Quality Verification Strategy
*What verification suite will guarantee web portal stability?*
- **Selected Decision:** **Option A: Playwright for E2E critical path tests + Vitest for utility unit tests.**
- **Rationale & Specification:** Automated headless Playwright tests verify critical paths: Admin Login $\to$ Driver Document Review $\to$ Live Map Load $\to$ Anomaly Alert Acknowledgment.
- **⟳ R2 (D20):** Web tests plug into the shared **GitHub Actions CI** pipeline alongside backend (`pytest` + PostGIS testcontainers) and mobile (Flutter `integration_test`) suites, gated on the **OpenAPI-regen diff check** and the **anti-slop token lint** (doc 06·Q20). Full strategy: doc 00 §6·D20 and the doc 05 addendum.

#### 19. Build Tooling & Environment Configuration
*What tooling will power the frontend build pipeline?*
- **Selected Decision:** **Option A: Vite with TypeScript strict mode enabled (`noImplicitAny: true`, `strictNullChecks: true`).**
- **Rationale & Specification:** Fast sub-second build times, strict static typing to prevent runtime null pointer crashes, and zero legacy Webpack configuration baggage.

#### 20. Hosting & Production Deployment Target
*Where will the web portal be hosted for supervisor demonstration and production?*
- **Selected Decision:** **Option B: Multi-container Docker Compose deployed on a Linux VPS (or running locally for defense).**
- **Rationale & Specification:** Nginx reverse proxy serves static Vite assets from `/var/www/html` and proxies `/api` and `/ws` to FastAPI. Docker Compose enables identical replication across developer laptops and cloud servers.

---
