# 🧭 Domain 00: Architect Recommendations — SmartRide Genesis Review

> **HEISENBERG OS GENESIS SUITE — ARCHITECT SYNTHESIS**
> **Task:** `SMART-RIDE-GENESIS-REVIEW` (architecture)
> **Author:** Agent (architect pass) — for review by Daniyal Haider & Umer Khalid
> **Inputs:** `SmartRide (Final Version).docx` proposal + genesis docs `01`–`06`
> **Status:** PROPOSED (Round 2 applied — D10–D23) — PENDING HUMAN APPROVAL
> **Downstream:** feeds `ADR-0001…0004`, `DDR-0001`, `AIDR-0001…0002`, `FDR-0001…0004`

---

## 0. Purpose of this document

This is the architect's consolidated answer set for the 120-question Genesis
Interview. It records:

1. The **recommended stack** (my opinionated pick for fastest development *and*
   lowest long-term maintenance for a 2-person FYP).
2. Where I **agree** with the existing draft answers (`01`–`06`) — the majority.
3. Where I **diverge or refine**, with rationale.
4. How the draft **reconciles with the proposal**, including justified deviations.

The existing domain drafts remain the source of truth per-question; this document
overrides them only at the numbered deltas in §3, which are also edited in-place
in `01`–`06` (look for lines tagged **`⟳ Architect revision:`**).

---

## 1. Recommended stack (single-page answer)

| Layer | Recommendation | Why (dev speed + maintenance) |
|---|---|---|
| **Mobile app** | **Flutter**, single codebase, Rider/Driver role switch | One Dart codebase for a 2-person team; shared models, tokens, auth. Avoids dual-repo drift. |
| Mobile state/arch | **Riverpod 2 + Freezed + Clean Architecture** | Compile-time-safe DI, auto-disposal of socket streams, testable repositories. |
| Mobile maps | **`google_maps_flutter`** | Best address/landmark accuracy in Pakistan; native marker rotation. |
| Mobile background GPS | **Android Foreground Service** (`flutter_background_service` + `geolocator`) — **primary target**; iOS best-effort | Android is the demo device reality; iOS background location is OS-restricted (see §3 D5). |
| Mobile storage | **`flutter_secure_storage`** (Keystore/Keychain) for tokens + **hive_ce** (maintained Hive fork) for cache | Hardware-backed credential protection; sub-ms local cache (D21). |
| Mobile realtime | **WebSockets (active rides/bidding) + FCM (background wake)** | Sub-50ms foreground latency; reliable terminated-app notifications. |
| **Web admin/dispatcher** | **Vite + React 18 + TypeScript (SPA)** | Authenticated command center; no SEO/SSR needed; instant HMR. |
| Web map engine | **MapLibre GL JS** via `react-map-gl/maplibre` + free vector tiles (OSM/Protomaps/MapTiler free tier) | **Open-source, no per-MAU billing** (see §3 D1). WebGL 60fps live fleet rendering. |
| Web state | **TanStack Query** (server cache) + **Zustand** (UI state) | Clean server/client separation, minimal boilerplate. |
| Web UI kit | **Tailwind CSS + shadcn/ui (Radix)** | Accessible primitives + token-driven styling (Picasso). |
| Web tables | **TanStack Table + `@tanstack/react-virtual`** | Headless, virtualized 1k+ row filtering. |
| **Backend** | **Python 3.12 + FastAPI (Uvicorn/Starlette)**, **modular monolith** | One language with the AI stack; async I/O + native WebSockets + auto OpenAPI. No premature microservices. |
| ORM/migrations | **SQLAlchemy 2.0 (async) + GeoAlchemy2 + Alembic** | Async `asyncpg`, native PostGIS types, versioned reversible migrations. |
| **Database** | **PostgreSQL 16 + PostGIS** | Gold-standard geospatial: GiST R-trees, `ST_DWithin`/`ST_Buffer`/`ST_LineLocatePoint`, ACID. |
| Cache/realtime bus | **Redis** (GEOADD/GEOSEARCH + Pub/Sub + token blacklist + rate-limit) | RAM-speed live positions; keeps 1s pings off Postgres. |
| Background workers | **Dedicated worker container: APScheduler + process pool** (replaces Celery — D17/A3) | Isolates nightly DEAP GA + batch scoring off the event loop; schedules the provisional 20:00 + final 22:15 runs (D10). |
| **AI/ML** | **scikit-learn** (Logistic Regression default, Random Forest challenger), **DEAP** GA, **shapely/geopandas**, numpy/pandas | Tabular-friendly, interpretable, academically defensible. |
| Model persistence | **`joblib`** in a versioned registry (`models/v1/*.joblib` + metadata JSON) | Standard, hot-reloadable into FastAPI memory. |
| Anomaly detection | **Deterministic Fréchet/corridor geometry** (Shapely) — **no TFLite** | Testable, explainable, hits 95% on simulated deviations (see §3 D3). |
| Cold-start data | **Synthetic trajectory generator** (Lahore corridors) | Trains/validates models before live beta. |
| **API contracts** | **OpenAPI-first**: FastAPI spec → `openapi-typescript` (web) + generated **Dart** client (mobile); **Zod derived from the spec** | Kills validation drift mechanically (the real "Escher" enforcement — see §3 D6). |
| File/doc storage | **Cloudflare R2** (free egress) + pre-signed URLs, private ACL | Cheap, direct client upload, time-limited CNIC access. |
| Gateway/TLS | **Nginx** reverse proxy + **Let's Encrypt** (TLS 1.3) | Standard, buffers slow clients, routes `/api`, `/ws`, `/admin`. |
| Packaging/deploy | **Docker Compose** (`postgres`, `redis`, `api`, `worker`, `web`) → **single Linux VPS** (Hetzner/DO, 4 vCPU / 8 GB) | One-command reproducible demo; live HTTPS for on-road tests. |
| Backup | **Nightly `pg_dump` → encrypted R2** | Simple, robust, zero data loss in testing. |
| Auth | **Firebase Phone Auth (OTP) + Google Sign-In (`@cuilahore.edu.pk` domain check)** → backend issues own **JWT** (15 min access / 30 d refresh, Redis revocation) | Low-friction Pakistani onboarding; backend-owned token lifecycle. |
| Payments | **Simulated in-app wallet + weekly cash-settlement ledger** — no real gateway | Cash dominates PK transit; avoids merchant/compliance burden (see §3 D4). |
| Repo layout | **Monorepo** (`apps/mobile`, `apps/web-admin`, `services/backend`, `packages/contracts`) | Shared contracts, fewer merge collisions for 2 devs. |

---

## 2. Where I agree with the existing draft (keep as-is)

The following domain decisions are well-reasoned and are **endorsed unchanged**
(except where the Round 2 deltas in §6 explicitly supersede an item — e.g.
Celery → APScheduler (D17), Hive → hive_ce (D21), GA 20:00 batch → 22:15 final run (D10)):

- **01 Web:** SPA scope; TanStack Query + Zustand; shadcn/ui + Tailwind; JWT-in-
  HttpOnly-cookie RBAC; anomaly banner + audio beacon; side-by-side doc review;
  TanStack Table + virtualization; React Hook Form + Zod; Playwright + Vitest;
  Vite strict TS; Nginx/Docker deploy.
- **02 Mobile:** single Flutter app + role switch; Riverpod + Clean Arch +
  Freezed; Google Maps; adaptive GPS throttling (3s moving / 10s idle / >15°
  heading); WS + FCM hybrid; Hive offline queue w/ backoff; SOS 3-vector;
  gender DB-level filter; secure storage; feature-first modularization.
- **03 User:** dual student+corporate focus; hybrid peer/pro driver supply;
  flexible weekly/monthly subs; 1-tap evening confirmation; Market-Fair
  anchoring; women-only hard filter; 12h penalty-free skip; 45-min automated
  backup; smart-corner pickup; 5-min grace; two-way ratings→score; reassuring
  anomaly prompt; live-share parent link; exam-mode toggle; CO₂ badges.
- **04 AI/ML:** integer-encoded GA chromosome; weighted multi-objective fitness;
  strict hard-constraint feasibility; GA operators (Pc=0.8, Pm=0.15, k=3,
  P=100, G=50); inverse-exponential α decay; rule-score weights; synthetic data
  generator; no-show feature set; two-stage mitigation; 3-tier reassignment;
  μ+1.65σ probabilistic ETA; Fréchet corridor anomaly; Roads API snapping;
  latency budget; nightly 20:00 GA batch; partitioned gender optimization;
  joblib registry; evaluation suite.
- **05 Backend:** modular monolith; FastAPI; Postgres+PostGIS; SQLAlchemy 2.0 +
  GeoAlchemy2 + Alembic; Redis geo+pub/sub; Celery+Beat; GiST indexes;
  `SELECT…FOR UPDATE` seat locking; 3NF schema; JWT lifecycle; slowapi rate
  limits; R2/S3; JSON error envelope; structlog + correlation IDs; seed script;
  Nginx; Docker Compose; pg_dump backups; single VPS.
- **06 UI/HCI:** Ethereal Glass archetype; Geist Sans/Mono; emerald palette +
  semantic tokens; concentric radius; double-bezel; island CTA; ≥48px targets;
  PACT constraints; KLM <2s booking; 6-state matrix; 4-stage feedback; 3-slide
  onboarding; slide-to-SOS; violet women-only seal; bidding gauge; CLS=0
  skeletons; spring motion + reduced-motion; WCAG 2.2 AA; helpful empty states;
  anti-slop regex lint.

---

## 3. Deltas — where I diverge or refine (the reviewable changes)

Each delta is edited in-place in the relevant domain doc, tagged
**`⟳ Architect revision:`**.

### D1 — Web map engine: **MapLibre GL JS** instead of Mapbox GL JS  *(doc 01, Q3)*
- **Change:** Use `maplibre-gl` via `react-map-gl/maplibre` with free vector tiles
  (OpenStreetMap / Protomaps / MapTiler free tier). Keep the WebGL rationale.
- **Why:** Mapbox GL JS v2+ is under a proprietary license with per-MAU billing
  and telemetry; MapLibre is the community fork (API-compatible), free, and
  self-hostable — materially better for an FYP budget and for maintenance after
  graduation. If Mapbox credits are available via the university, Mapbox remains
  an acceptable drop-in.

### D2 — ML driver scorer: **calibrated Logistic Regression default, RF challenger**  *(doc 04, Q7)*
- **Change:** Ship **Logistic Regression** as the production `MLScore` model with
  **probability calibration** (isotonic or Platt); keep **Random Forest** as the
  offline challenger/compare model for the defense.
- **Why:** Beta data will be small; RF overfits and its raw probabilities are
  poorly calibrated. The downstream no-show threshold (`P ≥ 0.65`) and the
  `α·Rule + (1−α)·ML` blend both assume **meaningful probabilities**, so
  calibration is required, not optional. LR is also more explainable for the
  thesis. Evaluate both with cross-validated ROC-AUC + Brier score.

### D3 — Anomaly detection: **drop TFLite, keep deterministic geometry**  *(doc 04, Q13; reconciles proposal §9.1)*
- **Change:** The primary detector stays the **spatio-temporal corridor +
  Fréchet/point-in-buffer** approach (Shapely). Remove the proposal's
  "TensorFlow Lite for anomaly models" requirement. Optionally add a learned
  residual model *only if* time permits.
- **Why:** The proposal's success criterion is "≥95% accuracy in **simulated**
  tests" — a deterministic geometric corridor meets this, is fully explainable to
  examiners, and has no on-device model-training/serving burden. A TFLite model
  would need labeled anomaly data we don't have and adds a fragile dependency.

### D4 — Payments: **simulated wallet + cash ledger, no real gateway**  *(doc 03, Q6)*
- **Change:** Make explicit that FYP scope is a **simulated** in-app wallet and a
  **weekly cash-settlement ledger** recorded between rider and driver. **No**
  live JazzCash/Easypaisa/Nayapay integration and **no real money movement**.
- **Why:** Real payment rails require merchant accounts, KYC, PCI-style
  obligations, and sandbox access the team can't realistically obtain for the
  defense. The proposal never promised real settlement; the escrow-ledger
  *simulation* fully demonstrates the concept.

### D5 — Mobile background GPS: **Android-first, iOS best-effort**  *(doc 02, Q4)*
- **Change:** Declare **Android Foreground Service** the primary, fully-supported
  tracking target; **iOS** location is best-effort within OS background limits.
- **Why:** Flutter iOS background location is tightly restricted (significant-
  change / limited background modes). The demo and beta fleet in Lahore are
  Android-dominant. Stating this prevents an iOS limitation from derailing demo
  day and keeps the tracking contract honest.

### D6 — Contracts: **OpenAPI-first codegen instead of hand-mirrored schemas**  *(docs 01 Q15, 05; README)*
- **Change:** Treat the **FastAPI OpenAPI spec as the single source of truth**.
  Generate the **TypeScript** client/types (`openapi-typescript`) for web and a
  **Dart** client (`openapi-generator` / `swagger_parser`) for mobile; derive
  **Zod** validators from the spec rather than hand-writing them.
- **Why:** Doc 01 Q15's "Zod mirrors Pydantic" only holds if a human keeps them in
  sync — that's exactly the drift Escher forbids. Codegen makes "no validation
  drift" a **mechanical** guarantee and removes a whole class of maintenance bugs.

### D7 — WebSocket scaling: **single-process manager at demo scale; Redis backplane optional**  *(doc 05, Q6)*
- **Change:** Default to a **single-process in-memory `ConnectionManager`** with
  heartbeat for the supervisor demo and beta. Keep the **Redis Pub/Sub backplane**
  documented as **optional production hardening** for multi-worker fan-out.
- **Why:** Multi-worker WebSocket fan-out is real infra you don't need for tens of
  concurrent devices. Building it now is premature scaling that costs maintenance.

### D8 — Web admin portal: **phase after the mobile core**  *(doc 01, header note)*
- **Change:** Keep all web tech choices, but explicitly **sequence the dispatcher
  portal after the core mobile+backend loop**, matching the roadmap (Team Member 2,
  Activity 07 — Admin dashboard, **March 2027**). The portal is a secondary
  surface, not a launch blocker.
- **Why:** Protects the critical path (recurring rides → matching → GA carpool →
  tracking → anomaly) from being starved by a second full frontend early on.

### D9 — Privacy & data minimization for sensitive fields  *(docs 03 Q7, 06 Q14)*
- **Change:** Add a standing constraint: **gender, CNIC, and location history are
  sensitive** — store the minimum, encrypt at rest, restrict access, and log every
  admin access to CNIC/gender data. Women-only filtering happens at the DB/API
  layer with the raw gender value never exposed to other clients.
- **Why:** The gender-safety and CNIC-verification features are core differentiators
  but carry real harm if leaked. This is both an ethics and an FYP-rubric win.

---

## 4. Reconciliation with the proposal (deviations, all justified)

| Proposal statement | Final decision | Justification |
|---|---|---|
| DB: "Firebase **or** MongoDB" | **PostgreSQL + PostGIS** | Native geospatial ops + ACID for seat locking; Mongo/Firebase would force custom spatial indexing. |
| Backend: "Node.js **or** Python" | **Python (FastAPI)** | Single language across API + AI (DEAP/sklearn/shapely). |
| Mobile: "Flutter **or** React Native" | **Flutter** | Better background-GPS + custom map + offline control for this use case. |
| "TensorFlow Lite for anomaly models" | **Deterministic geometry (no TFLite)** | Meets the 95% *simulated* criterion; explainable; no training/serving burden (D3). |
| Payments implied via wallet | **Simulated wallet + cash ledger** | No real gateway/merchant obligations in FYP scope (D4). |
| "Google Maps API for route/distance" | **Google Maps (mobile + Roads/Distance Matrix) AND PostGIS (storage/spatial)** | Complementary: PostGIS stores/queries, Google snaps roads & computes travel time. |
| Out of scope: real-time traffic navigation | **External Google Maps/Waze handoff** | Consistent — no embedded turn-by-turn SDK. |

Everything else in the proposal (hybrid scoring formula, GA carpool, no-show
prediction, probabilistic ETA, gender constraint, anomaly detection, fare
negotiation, automated reassignment, Agile/Scrum) is fully preserved.

---

## 5. Suggested next steps after approval

1. Approve/amend the deltas D1–D23 (Round 2 deltas and mandatory amendments: §6).
2. Generate the missing Heisenberg artifacts for this task
   (`architecture-analysis.md`, `design.md`) from this synthesis.
3. Synthesize the accepted decisions into `docs/adr/` (ADR-0001…0004, DDR-0001,
   AIDR-0001…0002, FDR-0001…0004) and update `ADR-INDEX.md`.
4. Scaffold the monorepo (D6) and the master WBS (`roadmap_wbs.md`).

---

## 6. Round 2 deltas (D10–D23) — applied 2026-09-28

A second review pass endorsed D1–D9 and surfaced fourteen further deltas, three
of which carry mandatory amendments. Each is edited in-place in `01`–`06`,
tagged **`⟳ R2:`**.

| ID | Delta | Docs · Qs |
|---|---|---|
| **D10** | GA scheduling fix: provisional run 20:00, **final run 22:15 after the confirmation lock**; **silence = confirmed** (backstopped by the no-show model). Repairs the contradiction where the GA ran at 20:00 — *before* the 22:00 skip deadline in doc 03·Q4. | 03·Q4, 04·Q16, 05·Q7 |
| **D11** | **Lazy/batched Roads API snapping**; the safety hot path runs on raw GPS + Shapely corridor math (300 m corridor ≫ ±15 m jitter), so anomaly detection never blocks on a paid third-party API. Snapping is deferred to batch enrichment for evidence and ETA quality. | 04·Q13–Q14 |
| **D12** | **Billing-aware Firebase Phone Auth**: register test-device OTP codes for development, add an email-link fallback, and do **not** assume every student holds a `@cuilahore.edu.pk` Google account (many use personal Gmail). | 02·Q13 |
| **D13** | **SOS vectors (with A1):** rider-side OS SMS intent with live-tracking link (free, from the rider's own SIM) **plus** a server-side vector that requires **zero rider action** — persisted SOS → dispatcher console → FCM/SMS link to emergency contacts. | 02·Q11 |
| **D14** | **Descoped masked voice calling → chat + tap-to-call (with A2):** scoped number reveal, never for women-only rides. Preserves D9. | 03·Q16 |
| **D15** | **In-app OEM battery-optimization exemption screen** (Xiaomi/OPPO/Infinix/Tecno settings deep links + `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`). Foreground-service notifications alone do not survive aggressive OEM killers — this is the difference between "works in demo" and "works in beta". | 02·Q4 |
| **D16** | **Persist-before-fanout for safety events:** every SOS/anomaly is written to Postgres *before* any Redis Pub/Sub fan-out (at-most-once delivery must not silently drop a life-safety alert); dispatcher consumes a durable alert queue. | 05·Q6, 01·Q8 |
| **D17** | **Celery → APScheduler + process pool (with A3):** deliberate team call to shrink operational surface; must run in a dedicated worker container, recorded as an explicit ADR. | 05·Q7, 04·Q20 |
| **D18** | **ETA cold-start prior:** seed μ/σ per segment from the synthetic trajectory generator, then Bayesian-decay toward empirical statistics as real trips accumulate — the same cold-start philosophy as the α-decay blend. | 04·Q12 |
| **D19** | **Measurable gender-safety metric:** replace the unfalsifiable "100% positive perception" with **≥90% agreement on a "felt safer" Likert item + SUS ≥ 70**. | 03·Q20 |
| **D20** | **Test strategy (fills the suite's biggest gap):** backend — `pytest` + async `httpx` + **PostGIS testcontainers**; mobile — Flutter `integration_test` on the golden path (onboard → subscribe → confirm → track); **GitHub Actions CI** wired to the OpenAPI-regen diff check (enforces D6), the token/anti-slop lint (doc 06·Q20), and a deployed-build smoke test. | 05·addendum, 02·addendum, 01·Q18 |
| **D21** | **Library hygiene:** swap unmaintained **Hive → `hive_ce`** (community edition; re-verify at implementation — ecosystem churns fast); **pin React 19** (stop "18/19" drift); document the **asyncpg geometry WKB codec** registration (GeoAlchemy2 + asyncpg returns hex-WKB strings without it). Also verify the foreground-service plugin choice (`flutter_background_service` vs `flutter_foreground_task`) against current maintenance status. | 02·Q7/Q16, 01·Q2, 05·Q4 |
| **D22** | **Dispatcher console & schema refinements:** persistent **anomaly alert queue with acknowledgment states** (banner alone loses history); **list-first capacity view** with the Gantt deferred (aligns D8); `sensitive_access_log` table for every admin read of gender/CNIC data (operationalizes D9). | 01·Q8/Q10/Q17, 05·Q10 |
| **D23** | **GA defense package:** **greedy-insertion baseline comparison** (proves doc 04·Q16's ">65% overlap vs greedy" claim instead of asserting it), weight-sensitivity analysis over $(w_1,w_2,w_3)$, probability **calibration curves** (supports D2), and generation-wise **convergence plots**. | 04·Q16, 04·Q19 |

### Mandatory amendments (conditions of adoption)

- **A1 (on D13):** The server-side SOS vector must function with **zero rider
  action** (persisted event → dispatcher console + FCM/SMS link to emergency
  contacts). The OS SMS intent is an *additional* rider-initiated vector, not a
  replacement — an incapacitated rider or a confiscated phone must not disable
  the safety pipeline.
- **A2 (on D14):** Number reveal is scoped: `tel:` links appear **only** to
  parties confirmed on *that day's* ride, **only** after booking lock, with an
  in-app consent notice, and **auto-expire at ride end**. **Women-only rides
  never reveal numbers** — chat + canned responses only. This preserves D9.
- **A3 (on D17):** The APScheduler process must live in a **dedicated worker
  container, never inside the FastAPI process** — an API restart during demo
  week must not silently cancel the nightly GA. Retry/observability parity with
  Celery is manual; record the tradeoff in `ADR-0005` (Background Task
  Runner).
