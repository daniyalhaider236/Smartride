# SmartRide Genesis Review — Shared Understanding

> **Task ID:** `SMART-RIDE-GENESIS-REVIEW`  
> **Artifact:** `.heisenberg/artifacts/SMART-RIDE-GENESIS-REVIEW/understanding.md`  
> **Stage:** Stage 1 — Concept-to-Code Bridge / preparatory analysis  
> **Disposition:** **NOT AN APPROVAL.** This document records the mental model and evidence gaps needed before architecture analysis, design, or implementation. It does not accept any Genesis selection or ADR.  
> **Generated:** 2026-09-28

## Receipt and scope

| Field | Recorded value |
|---|---|
| Active task | `SMART-RIDE-GENESIS-REVIEW` |
| Task type / status | `architecture` / `planned` |
| Skill used for this artifact | `concept-to-code-bridge` |
| Skill source | `skills/core/conceptual-understanding/SKILL.md` |
| Skill version | `2.1.0` (skill front matter) |
| Skill registry | `.heisenberg/skills.json` maps `concept-to-code-bridge` to this source and `understanding.md` |
| Product-code edits | None |
| Genesis/ADR edits | None |
| GrapeRoot | Not required by the task manifest and not available in the current tool set; graph-specific evidence is `UNKNOWN` |
| Policy validation | `python scripts/heisenberg_guard.py validate --workspace .` returned `valid: true` with no errors or warnings before artifact creation |
| Naming note | The skill's generic example uses `task_X_Y_understanding.md`; the active manifest explicitly requires `understanding.md`, so the manifest-controlled name is used |

### Files in task scope — all seven inspected in full

1. `docs/genesis/README.md`
2. `docs/genesis/01-frontend-web-genesis.md`
3. `docs/genesis/02-mobile-app-genesis.md`
4. `docs/genesis/03-user-perspective-genesis.md`
5. `docs/genesis/04-ai-ml-integration-genesis.md`
6. `docs/genesis/05-system-backend-design-genesis.md`
7. `docs/genesis/06-ui-ux-hci-genesis.md`

### Additional evidence inspected

- `SmartRide (Final Version).docx`, extracted read-only: all 338 text paragraphs, four tables, footnotes/endnotes/footer/metadata streams, and all seven embedded images.
- `docs/adr/ADR-INDEX.md`.
- `.heisenberg/tasks/SMART-RIDE-GENESIS-REVIEW.json`.
- `.heisenberg/policy.json`, `.heisenberg/skills.json`, and `.heisenberg/schemas/task-manifest.schema.json`.
- `AGENTS.md` policy supplied for the workspace.
- `core/rules/02-wbs-lifecycle.md` v2.1.0 and `core/rules/03-adr-governance.md` v2.0.0.
- Official modernity/safety references listed in §8.

Personal phone numbers, email addresses, signatures, and submission IDs present in the proposal were inspected but are intentionally not reproduced because they are irrelevant to the system mental model.

## Evidence tiers and truthfulness ledger

| Tier / tag | Meaning | Sources in this review |
|---|---|---|
| **T1 — `VERIFIED-REPO`** | Directly inspected repository policy, manifest, Markdown, or command output | Seven Genesis files, ADR index, task/policy/skill files, validator output |
| **T2 — `VERIFIED-PROPOSAL`** | Directly extracted from the supplied DOCX; verifies what the proposal says, not that the system exists or works | Proposal paragraphs/tables/images |
| **T3 — `VERIFIED-EXTERNAL`** | Confirmed against current official documentation retrieved on 2026-09-28 | Redis, OWASP, Android, Firebase, PostGIS, FastAPI |
| **T4 — `INFERRED`** | Logical synthesis across sources; must be validated during architecture/design | Boundaries, risks, implied data ownership, proposed end-to-end behavior |
| **T5 — `UNKNOWN`** | Not established by inspected evidence | Implemented code, deployed services, measured performance, accepted technology choices, exact contracts |

A `VERIFIED` source statement can still describe a **proposal**. Evidence that a document selects FastAPI, for example, does not prove FastAPI is accepted, installed, implemented, deployed, or benchmarked.

---

# 1. Visual Architecture and System Topology

## 1.1 Status-aware topology

```mermaid
flowchart TD
    subgraph People[People and operating roles]
        Rider[Rider / recurring commuter]
        Driver[Peer driver / professional captain]
        Ops[Dispatcher / safety officer / admin]
        Guardian[Parent or guardian]
    end

    subgraph Clients[Proposed client surfaces]
        Mobile[Unified Flutter mobile app]
        Portal[Vite React admin portal]
        Share[Public live-share web view]
    end

    subgraph Edge[Proposed platform boundary]
        Nginx[Nginx TLS reverse proxy]
        API[FastAPI REST and WebSocket gateway]
    end

    subgraph Domain[Proposed modular core]
        Auth[Identity, verification, RBAC]
        Schedule[Recurring subscriptions and daily rides]
        Match[Driver scoring and assignment]
        Pool[Carpool optimizer]
        Bid[Fare negotiation and settlement ledger]
        Safety[Telemetry, anomaly and SOS orchestration]
        Admin[Review, audit and operational override]
    end

    subgraph Data[Proposed state and workers]
        PG[(PostgreSQL and PostGIS system of record)]
        Redis[(Redis cache, location and fan-out)]
        Celery[Celery workers and scheduler]
        Objects[(Private object storage)]
        Models[(Versioned ML artifacts)]
    end

    subgraph External[External dependencies]
        Maps[Google Maps and Roads]
        FCM[Firebase Auth / FCM]
        SMS[SMS, phone and wallet providers]
    end

    Rider --> Mobile
    Driver --> Mobile
    Ops --> Portal
    Guardian --> Share
    Mobile --> Nginx
    Portal --> Nginx
    Share --> Nginx
    Nginx --> API
    API --> Auth
    API --> Schedule
    API --> Match
    API --> Pool
    API --> Bid
    API --> Safety
    API --> Admin
    Domain --> PG
    Domain --> Redis
    Domain --> Celery
    Admin --> Objects
    Match --> Models
    Pool --> Maps
    Safety --> Maps
    Auth --> FCM
    Schedule --> FCM
    Safety --> SMS
```

**Epistemic status:** The user roles and capabilities are `VERIFIED-REPO` from the Genesis suite. The concrete topology is the best `INFERRED` synthesis of the selected options in `01`, `02`, `04`, and `05`; it is not an implementation map. No product source symbol, deployment, database, queue, or route was inspected or claimed to exist.

## 1.2 Proposal versus current Genesis mental model

| Dimension | March 2026 proposal | Current repository Genesis (September 2026) | Correct interpretation now |
|---|---|---|---|
| Core problem | Daily commuters repeatedly book one-off rides; drivers face unpredictable scheduling and earnings | Same core problem, expanded into recurring confirmation, safety monitoring, admin oversight, bidding, and operational recovery | **Stable intent:** predictable recurring commuting is the product center |
| Primary product | A cross-platform mobile prototype for riders and drivers | Unified Flutter rider/driver app plus web mission-control portal and live-share web view | **Scope expanded** beyond the proposal's mobile-first prototype |
| Architecture | Client/server; alternatives remain open: Flutter or React Native, Python or Node.js, Firebase or MongoDB | Draft selections: Flutter/Riverpod, Vite/React, FastAPI modular monolith, PostgreSQL/PostGIS, Redis, Celery | Genesis narrows alternatives, but no selection is accepted |
| Intelligence | Hybrid rule/ML assignment, cancellation risk, probabilistic ETA, route anomaly detection, GA carpooling | Formulas, thresholds, libraries, batch windows, workers, and evaluation metrics are added | Genesis is a detailed hypothesis/specification, not validated behavior |
| Safety | Gender preference, anomaly detection, backup reassignment | Women-only partitioning, SOS, dispatcher escalation, live sharing, document verification | Safety responsibility and data sensitivity increase materially |
| Operations | Admin dashboard appears in the roadmap | Full dispatcher/admin console with document review, fleet telemetry, alerts, audit, settlement visibility | Human operations become a first-class subsystem |
| Governance | Proposal describes a project plan | Every Genesis file says `PENDING HUMAN REVIEW`; every indexed ADR/FDR/AIDR/DDR is `PROPOSED` | **No architectural decision is accepted** |

`VERIFIED-PROPOSAL`: proposal paragraphs 69–91 establish the problem, scope, and objectives; paragraphs 176–199 retain framework/database alternatives; paragraphs 201–217 define prototype success criteria. The embedded capability graphic labels hybrid scoring, cancellation-risk modeling, and genetic optimization as additions relative to an “original” SmartRide concept. The embedded Gantt schedules work from August 2026 through May 2027.

`VERIFIED-REPO`: `docs/genesis/README.md:12-25` defines a 120-question, six-domain Stage 0 suite; each domain header marks itself pending human review; `docs/adr/ADR-INDEX.md:14-22` marks all nine indexed records `PROPOSED`. ADR governance (`core/rules/03-adr-governance.md:123-125`) says an agent cannot accept a proposal without explicit human sign-off.

---

# 2. Physical Analogy and Mechanical Model

SmartRide is best understood as a **recurring school-bus timetable combined with a railway dispatch room**, not as a faster taxi-booking button. Riders publish a repeating timetable; drivers publish corridors, capacity, and availability; a dispatcher assembles tomorrow's roster, checks hard safety/capacity rules, and keeps backup vehicles ready. During a trip, location reports act like signal-box updates: they inform riders and operators whether the vehicle remains on its expected corridor, while exceptions move to a human safety workflow.

### Analogy breakdown

A physical dispatcher can directly see a bus, speak to a driver, and exercise judgment. SmartRide instead receives delayed, noisy, permission-dependent GPS and network messages; a missing ping can mean a tunnel, battery optimization, revoked permission, device failure, or danger. Therefore, model scores and route deviations cannot be treated as proof of intent or safety, and push/WebSocket delivery cannot be treated as guaranteed emergency dispatch.

### Two-sentence explanation for a ten-year-old

You tell SmartRide which days and times you travel, and it tries to arrange the same safe ride without making you book again every morning. If the planned driver or route changes, it tries a backup and tells people who can help, but phones and networks can fail, so humans still need a clear safety process.

---

# 3. Why and What Triad

## 3.1 Why does this review exist?

The proposal's product intent is coherent, but the Genesis suite converts broad alternatives into 120 detailed selections spanning safety, payments, identity, geospatial processing, machine learning, UI, and deployment. Treating those generated selections as settled architecture would silently approve a much larger and riskier product than the proposal. This review establishes a shared, evidence-tagged model before any ADR acceptance, design, or code.

## 3.2 What is the concept?

The product concept is a **recurring mobility orchestration platform** with five interacting loops:

1. recurring demand and driver availability capture;
2. constrained matching and carpool formation;
3. daily confirmation, assignment freeze, and backup reassignment;
4. negotiated fare and settlement accounting;
5. live telemetry, anomaly triage, and safety escalation.

The engineering concept for this review is **decision-state separation**: proposal intent, drafted Genesis choices, accepted ADRs, implemented code, and measured runtime evidence are different states and must not be collapsed into one.

## 3.3 What breaks if this review is skipped?

1. **False architecture certainty:** teams may implement Flutter/FastAPI/PostGIS/Redis/Celery as if accepted, violating ADR governance and making later human rejection expensive.
2. **Safety delivery gap:** Redis Pub/Sub and FCM can lose, delay, or downgrade messages, while the Genesis language implies instant, reliable escalation.
3. **Inconsistent daily roster:** an 8:00 PM optimization run conflicts with a 10:00 PM rider confirmation deadline, so the “frozen” assignment may include riders who later skip.
4. **Identity seam failure:** Firebase mobile identity, backend JWTs, cookie sessions, refresh-token revocation, and WebSocket authentication are each described, but their trust exchange is not.
5. **Unverifiable claims:** sub-10/50/150 ms latency, 60 fps, 65% battery savings, 95% accuracy/on-time guarantees, and fixed memory ceilings may become contractual expectations without benchmark protocols.

---

# 4. Users, Goals, Boundaries, and Six-Tier Abstraction Map

## 4.1 Users and goals

| User / stakeholder | Goal established by evidence | Critical concern |
|---|---|---|
| University student / office commuter | Configure a weekly or monthly pattern once; confirm or skip tomorrow; arrive predictably | Low effort, affordability, punctuality, safety, understandable recovery |
| Female commuter / driver using women-only mode | Restrict matching to verified women | Correct authorization and matching enforcement, privacy, inclusive policy definition |
| Peer commuter driver | Offset fuel cost with riders along an existing corridor | Minimal detour, predictable schedule, fair compensation |
| Professional captain | Gain recurring monthly demand | Utilization, transparent assignment and settlement, backup rules |
| Dispatcher / safety officer | Observe live trips, anomalies, SOS events, and intervene | Alert reliability, workload, false positives, escalation authority |
| Super administrator / verifier | Approve driver documents, govern subscriptions, audit actions | Least privilege, sensitive-document protection, immutable audit trail |
| Parent / guardian | Follow a rider through a shared link | Consent, link expiry, location privacy, revocation |
| University / campus operations | Understand recurring demand and partnership routes | Aggregate insight without unnecessary personal tracking |
| Project team / supervisor / examiners | Demonstrate a defensible prototype and evaluate algorithms | Honest scope, reproducible evidence, measurable criteria |

`VERIFIED-REPO`: primary personas and goals come from `03-user-perspective-genesis.md:12-25`, driver incentives from lines 17–20, safety and recovery from lines 42–55 and 77–95, and success expectations from lines 107–110. Admin roles/capabilities come from `01-frontend-web-genesis.md:12-15` and lines 42–55.

## 4.2 System boundary

### Inside the proposed SmartRide responsibility

- Identity linkage, user roles, verification status, and application authorization.
- Recurring subscriptions, daily instances, skip/confirmation policy, capacity, and assignment state.
- Driver corridor/availability capture, deterministic filtering, scoring, and carpool optimization.
- Fare offers/counters and a settlement ledger; the exact custody/payment boundary is unresolved.
- Telemetry ingestion, expected-route comparison, anomaly state, SOS intake, dispatcher acknowledgment, and audit.
- Mobile rider/driver experience, admin/dispatcher portal, and expiring guardian share view.
- Durable domain records, private verification documents, model artifacts, and operational observability.

### Outside or delegated

- Turn-by-turn navigation: the proposal excludes real-time traffic navigation; mobile Genesis proposes deep-linking to Google Maps/Waze rather than building navigation (`02:57-60`).
- Road data, geocoding, road snapping, push delivery, SMS/phone, and wallet rails are external services.
- Police, ambulance, and human emergency response are not operated by the software; the app can only request/route communication.
- A fully fledged commercial ride-hailing fleet, insurance regime, and regulatory operating model are outside the proposal (`SmartRide` proposal paragraph 76).

### Boundary still unknown

- Whether SmartRide holds funds, merely records external/cash settlement, or simulates payments for evaluation.
- Who legally verifies gender, CNIC, license, vehicle fitness, and university affiliation, and how disputes/corrections work.
- Data retention/deletion periods for identity documents, precise location history, chats, bids, model features, and audit records.
- Human safety coverage hours, alert service-level objectives, and what happens when no dispatcher is online.
- Whether the project is a demonstration prototype, closed university pilot, or production public service at each milestone.

## 4.3 Six-tier abstraction map

| Tier | Layer | Evidence-grounded project concept | Review status |
|---|---|---|---|
| 1 | User experience | Flutter rider/driver mode, one-tap confirmation, bidding sheet, SOS, Vite operations portal, live share | Drafted in `01`, `02`, `03`, `06`; not approved |
| 2 | Application/domain | Subscription, daily ride, assignment, carpool, bidding, anomaly, reassignment, document review | Domain boundaries are `INFERRED` from `04` and `05` |
| 3 | Framework | Riverpod/Clean Architecture, FastAPI/Starlette, SQLAlchemy async, Celery, React/TanStack/Zustand | Selected in Genesis, all decisions still proposed |
| 4 | Library/SDK | DEAP, scikit-learn, Shapely, GeoAlchemy2, Mapbox, Google Maps/Roads, Firebase, Hive | Proposed dependencies; versions/licenses not governed by accepted records |
| 5 | Runtime | Dart isolates/app lifecycle, Python async event loop, CPU worker processes, WebSocket connections, retries | Runtime behavior partly inferable; installed versions and capacity unknown |
| 6 | OS/hardware/network | Android foreground service and permissions, iOS background policy, GPS, TLS sockets, VPS CPU/RAM, device battery | External constraints are real; target-device behavior requires testing |

This task touches all six tiers **conceptually**, but it changes none of them.

---

# 5. End-to-End Flows and Decision Branches

## 5.1 Recurring schedule to completed daily ride

```mermaid
sequenceDiagram
    autonumber
    actor Rider
    actor Driver
    participant Mobile as Unified mobile app
    participant API as Proposed FastAPI boundary
    participant Schedule as Subscription and daily-ride domain
    participant Worker as Proposed optimizer worker
    participant Store as Proposed durable store
    participant Notify as FCM and WebSocket delivery
    participant Ops as Dispatcher

    Rider->>Mobile: Create recurring days, times, pickup, destination and constraints
    Mobile->>API: Submit authenticated schedule
    API->>Schedule: Validate identity, time window and policy
    Schedule->>Store: Persist subscription
    Driver->>Mobile: Publish corridor, availability, capacity and detour tolerance
    Mobile->>API: Submit driver availability
    API->>Store: Persist availability
    Worker->>Store: Read confirmed demand and eligible supply
    Worker->>Worker: Partition hard constraints, score and optimize
    Worker->>Store: Persist versioned assignment proposal
    Notify-->>Driver: Offer or assignment notification
    alt Driver accepts and starts
        Driver->>API: Confirm and start ride
        API->>Store: Transition daily ride state
        Notify-->>Rider: Driver and vehicle details
    else Driver inactive or declines
        API->>Worker: Request ranked backups
        Worker->>Store: Atomically replace or escalate assignment
        Notify-->>Rider: Updated driver or no-match recovery
        Notify-->>Ops: Escalate if recovery fails
    end
    Rider->>API: Confirm pickup / complete / report issue
    API->>Store: Finalize ride, settlement and outcome features
```

### Chronological zero-magic trace

1. **Trigger:** a rider creates a recurring schedule or confirms tomorrow's instance.
2. **Device validation:** the client checks required fields for usability, but this cannot replace server validation.
3. **Transport:** the app sends an HTTPS request through DNS/TCP/TLS and the reverse proxy to an ASGI server.
4. **Authentication and authorization:** an identity token/session must be verified and mapped to an internal user and role; the exact Firebase-to-JWT exchange is `UNKNOWN`.
5. **Contract validation:** the API parses dates, weekdays, coordinates, preferences, and bounds into a versioned request schema.
6. **Domain transaction:** subscription/daily-ride state is persisted atomically; retries need an idempotency key to avoid duplicate rides (`INFERRED`, not specified).
7. **Batch boundary:** a scheduler reads eligible confirmed rides and driver supply; the evidence does not resolve the 8 PM run versus 10 PM confirmation conflict.
8. **Feasibility:** capacity, time, detour, status, and women-only constraints remove invalid candidates before ranking.
9. **Optimization:** heuristics/ML rank candidates and DEAP may optimize carpool groups. Output is a proposal, not a safety guarantee.
10. **Commit:** assignments need a versioned, transactional state transition so competing worker runs or late changes do not overwrite a newer roster.
11. **Notification:** FCM/WebSocket informs clients. Delivery acknowledgment is not equivalent to user acceptance.
12. **Execution:** driver start, rider pickup, no-show, cancellation, and completion events advance a state machine.
13. **Learning/audit:** outcomes may become model features only after consent, quality checks, leakage controls, and a defined label; these controls are currently `UNKNOWN`.

## 5.2 Telemetry, anomaly, and SOS branch

```mermaid
flowchart TD
    Ping[Location sample with ride, device and sequence identity] --> Auth{Active authorized ride?}
    Auth -- No --> Reject[Reject, rate-limit and audit]
    Auth -- Yes --> Quality{Timestamp, accuracy and order acceptable?}
    Quality -- No --> Quarantine[Mark stale or low confidence]
    Quality -- Yes --> Persist[Update current location and durable evidence policy]
    Persist --> Corridor{Outside expected corridor or unauthorized stop?}
    Corridor -- No --> Fanout[Publish noncritical live view update]
    Corridor -- Yes --> Confirm{Threshold sustained and context checked?}
    Confirm -- No --> Observe[Continue observation without alarming]
    Confirm -- Yes --> Prompt[Create durable anomaly case and prompt rider]
    Prompt --> Safe{Rider responds safe within window?}
    Safe -- Yes --> Resolve[Record reason and resolve or monitor]
    Safe -- No --> Escalate[Notify dispatcher and emergency contacts]
    Escalate --> Ack{Human acknowledgment received?}
    Ack -- Yes --> Human[Human triage and documented action]
    Ack -- No --> Fallback[Retry through independent channel and escalation tree]
```

**Critical distinction:** Redis Pub/Sub is suitable for ephemeral map fan-out, not the sole record or delivery path for anomaly/SOS events. A safety event needs durable creation before notification, independent retries, deduplication, acknowledgment, and escalation. That is an `INFERRED` requirement based on official Redis delivery semantics, not an approved design.

## 5.3 Other primary flows

- **Driver onboarding:** capture documents → direct private object upload → create verification case → role-limited side-by-side review → approve/reject with reason → append admin audit record → notify driver.
- **Bidding:** calculate explainable market range → rider offer → authorized driver counter/accept → transactional session close → create agreed fare → record settlement status. The payment-custody boundary remains `UNKNOWN`.
- **Offline mobile events:** enqueue locally with stable event ID and device sequence → reconnect → authenticate → upload → server deduplicates and applies only valid state transitions. Strict chronological flushing must not allow one poison event to block a later SOS.
- **Guardian share:** rider explicitly creates a scoped, expiring, revocable link → unauthenticated viewer receives only minimum live status → access is logged → link expires at ride end.

---

# 6. Assumptions, Invariants, Contradictions, and Resolved Questions

## 6.1 Assumptions currently embedded in the drafts

| Assumption | Status / consequence |
|---|---|
| Users possess compatible smartphones, data service, GPS permission, and notification permission | `INFERRED`; failure modes must be first-class |
| A two-person team can implement mobile, web, backend, geospatial, AI, safety, payments, and operations by May 2027 | `UNKNOWN`; Gantt exists but no effort/risk model was evidenced |
| Sufficient trustworthy beta outcomes will exist to train supervised models | `UNKNOWN`; synthetic data cannot prove live predictive validity |
| Historical traffic and weather features are legally and technically available | `UNKNOWN`; providers, licenses, granularity, and data quality are unstated |
| Gender and university verification can be represented as reliable binary filters | `UNKNOWN`; policy, inclusivity, correction, fraud, and legal basis are unstated |
| Dispatchers are continuously available and trained | `UNKNOWN`; no staffing or escalation SLA appears in scope |
| Redis, FCM, WebSockets, and mobile background services provide safety-grade immediacy | Contradicted by official delivery/OS constraints |
| Model hot reload is safe and zero-downtime | `UNKNOWN`; no model compatibility, rollback, or in-flight consistency protocol exists |
| “Market fair” can be derived from fuel/distance without regulatory or bias issues | `UNKNOWN`; formula, source freshness, and dispute policy are incomplete |
| A single 4-vCPU/8-GB VPS can meet all API, map, worker, model, Redis, and PostGIS targets | `UNKNOWN`; no load model or benchmark supports it |

## 6.2 Material contradictions and ambiguities

| ID | Evidence conflict | Why it matters | Required resolution later |
|---|---|---|---|
| C1 | Proposal leaves Flutter/React Native, Python/Node, Firebase/MongoDB open; Genesis selects Flutter, FastAPI, and PostgreSQL/PostGIS | Draft refinement can be mistaken for approval | Competitive ADR analysis and explicit human acceptance |
| C2 | Every Genesis document is pending human review; every ADR index entry is `PROPOSED`; wording repeatedly says “Selected Decision” | “Selected” is not “accepted” under policy | Rename mental state in downstream work: candidate/proposal until accepted |
| C3 | Optimizer runs at 8:00 PM (`04:99-102`), while riders can confirm/skip until 10:00 PM (`03:27-30`) | The optimizer may freeze a stale roster | Align cutoff, run time, incremental repair, and notification semantics |
| C4 | Web/backend assume 1 GPS ping/sec (`01:22-30`, `05:32-35`); mobile specifies 3 seconds moving and 10 seconds stationary (`02:32-35`) | Capacity, battery, anomaly windows, rate limits, and storage differ by 3–10× | Define one adaptive sampling contract and server budget |
| C5 | Anomaly rule says 3 consecutive pings and “>45 seconds” (`04:80-87`); proposed sampling gives roughly 9 or 30 seconds | Threshold cannot simultaneously mean both count and duration | Make duration authoritative and derive sample count dynamically |
| C6 | Mobile says FCM high-priority messages bypass Doze (`02:47-50`) | Official Firebase says FCM *attempts* immediate delivery and may deprioritize; delivery can be delayed/missing | Remove guarantee language and design acknowledgment/fallback |
| C7 | Web says HttpOnly/SameSite JWT cookies make the portal “immune” to XSS token theft (`01:42-45`) | HttpOnly limits cookie reading but does not make the app immune to XSS or authenticated malicious actions; cookies also create CSRF concerns | Threat model XSS and CSRF separately; define CSP, encoding, CSRF, origin controls |
| C8 | Redis Pub/Sub is the live backplane for safety/anomaly updates (`01:27-30`, `05:32-40`) | Redis documents at-most-once delivery and permanent loss on disconnect | Separate ephemeral fan-out from durable safety event processing |
| C9 | Mobile auth uses Firebase Phone and Google domain sign-in (`02:72-75`); backend issues JWT access/refresh tokens (`05:86-89`); web uses cookie JWT (`01:42-45`) | Token issuer, exchange, audience, revocation, roles, and WebSocket authentication are unclear | Define one identity/session trust model per client type |
| C10 | Proposal excludes real-time traffic navigation; Genesis uses route tracking, traffic statistics, Roads API, and external navigation handoff | “Navigation,” “traffic prediction,” and “route monitoring” can be conflated | Preserve boundary: no in-app turn-by-turn; explicitly permit route analytics and deep links if accepted |
| C11 | User Genesis says automatic backup at 45 minutes (`03:52-55`); AI Genesis uses 45/30/20-minute stages (`04:66-72`); high-risk rider confirmation starts 60 minutes before (`04:61-64`) | Competing timers can reassign or surge the same ride | Define a single ride/reassignment state machine and timer ownership |
| C12 | User Genesis supports weekly cash or digital wallet with an “escrow ledger” (`03:37-40`); backend does not define custody, provider callbacks, reconciliation, or payment entities in its core schema list | Financial responsibility and correctness are undefined | Decide simulation vs ledger vs payment custody; create a dedicated decision/data model |
| C13 | Mobile local queue claims strict chronological flush (`02:42-45`) | One invalid old event can block urgent newer events; replay can duplicate state changes | Define priority lanes, idempotency, poison-event handling, and server transition rules |
| C14 | Backend proposes private object URLs for CNIC/license documents (`05:99-102`), but retention, malware scanning, redaction, viewer watermarking, and access audit are absent | High-impact identity data could leak or persist indefinitely | Establish privacy/security policy and document lifecycle |
| C15 | README maps downstream FDRs differently from domain headers and ADR index: FDR-0001/FDR-0002 titles do not consistently mean dashboard data, design tokens, or HCI standards | Governance references are ambiguous | Normalize record IDs/titles before acceptance |
| C16 | ADR-0004 summary says “Next.js 14 / Vite React,” while web Genesis selects Vite React specifically | The ledger does not communicate a single proposed outcome | Correct the proposed ADR summary after competitive analysis |
| C17 | Skill front matter lists feature/refactor/bug/ui/algorithm, while the registry requires it for architecture tasks and the active architecture manifest selects it | Policy sources disagree on applicability metadata | Treat the manifest/registry as active authority; reconcile metadata separately |
| C18 | Proposal success requires 95% anomaly accuracy; Genesis also uses 95% confidence language and a deterministic corridor rule | Accuracy, confidence, recall, false-alarm rate, and detection delay are different metrics | Define dataset, labels, confusion costs, threshold calibration, and acceptance protocol |
| C19 | “100% positive perception” of gender safety (`03:107-110`) is presented as a success benchmark | A subjective perception cannot realistically be guaranteed and could hide dissent | Replace with a measurable research target and report distribution/sample size |
| C20 | Proposal image calls hybrid ML, cancellation risk, and genetic optimization “new” relative to an original proposal, while the body treats them as current core objectives | Document lineage and baseline are unclear | Establish proposal revision history and the source-of-truth version |

## 6.3 Questions resolved by inspected evidence

| Question | Evidence-backed answer |
|---|---|
| Is this task implementation or approval? | No. The manifest is `planned`, the user requested preparatory analysis, and all decision records are proposed. |
| What is the stable product problem? | Repetitive booking and unpredictable supply for recurring student/corporate commutes. |
| Who are the primary participants? | Recurring riders and a hybrid of peer/professional drivers; operators/admins are necessary secondary users. |
| Is carpooling optional? | Yes in the proposal; when enabled, capacity, time, detour, and women-only constraints are intended to be hard constraints. |
| Is turn-by-turn navigation in scope? | No native turn-by-turn engine is proposed; mobile Genesis delegates navigation to Google Maps/Waze. |
| What is the proposed backend shape? | A FastAPI modular monolith with PostgreSQL/PostGIS, Redis, Celery, and object storage. It is not accepted. |
| What is the proposed mobile shape? | One Flutter app with rider/driver role switching, Riverpod/Clean Architecture, WebSockets while active, and FCM for passive delivery. It is not accepted. |
| What is the proposed web shape? | A Vite/React operations portal using WebSockets, Mapbox, TanStack Query/Table, Zustand, Tailwind, and shadcn/Radix. It is not accepted. |
| What is intended to remain durable? | Subscription, ride, assignment, audit, settlement, and safety state imply a relational system of record; documents imply private object storage. Exact retention is unresolved. |
| Is GrapeRoot required for this task? | No; the manifest explicitly sets `requires_graperoot: false`. |
| Does the proposal contain a delivery plan? | Yes; its text and embedded Gantt cover August 2026–May 2027, with team responsibilities. Feasibility is not proven. |
| Are performance/accuracy claims validated? | No benchmark, test result, deployed service, or product code was in the reviewed evidence. |

## 6.4 Questions still open

1. What is the explicit MVP for the FYP demonstration, and which capabilities are deferred?
2. Which proposed ADR/AIDR/DDR/FDR records will be reviewed first, by whom, and against what alternatives?
3. What is the canonical daily cutoff/run/re-optimization timeline?
4. What is the authoritative ride state machine, including retries, cancellation, no-show, reassignment, surge broadcast, and completion?
5. What event classes require durable delivery, what are their acknowledgment SLAs, and what independent safety channels exist?
6. How do Firebase identities become internal users/backend sessions, and how are roles/verification claims issued and revoked?
7. What are the legal basis, consent, correction, retention, and deletion rules for gender, CNIC, precise location, chat, and model features?
8. Does “wallet/escrow ledger” mean simulation, accounting-only, or custody of real funds?
9. What dataset and labeling process establish route anomaly, ETA, cancellation-risk, and matching performance without leakage or discrimination?
10. How does the system fail safely when maps, Roads API, FCM, Redis, PostgreSQL, SMS, object storage, or a client device is unavailable?
11. What operation is available when there is no eligible women-only driver or backup?
12. Which claims are prototype targets versus production service levels?

---

# 7. Cognitive Model to Evidence/Code Mapping

No product code is in the task's seven-file scope, no product source symbols were inspected, and GrapeRoot is unavailable/not required. Consequently, the “code symbol” column is deliberately `UNKNOWN`; document anchors are provided instead of invented symbols.

| Cognitive concept | Human mental model | Evidence anchor | Future code-level guardrail | Status |
|---|---|---|---|---|
| Recurring contract | A standing timetable, not a new taxi hail | `03:22-30`, proposal paragraphs 69–77 | Versioned subscription + generated daily instances + cutoff policy | `VERIFIED-REPO`; symbol `UNKNOWN` |
| Hard safety/capacity gate | A bus cannot accept a fifth passenger or violate a restricted pool | `04:23-26`, `04:104-107` | Server-side feasibility predicate and database constraints | Proposed; symbol `UNKNOWN` |
| Assignment ledger | Dispatcher roster with one current revision | `04:99-102`, `05:75-85` | Transactional assignment version and idempotent worker commit | `INFERRED`; symbol `UNKNOWN` |
| Gatekeeper | Identity plus role/verification check at every entry | `01:42-45`, `02:67-75`, `05:86-97` | Separate authentication, authorization, verification, and rate limits | Proposed; symbol `UNKNOWN` |
| Live signal | Location sample, not durable truth by itself | `02:27-35`, `04:80-92` | Sequence/timestamp/accuracy validation and stale-point rejection | `INFERRED`; symbol `UNKNOWN` |
| Safety case | An incident record that must outlive a socket | `02:62-65`, `03:77-80` | Durable event before fan-out, acknowledgment and escalation | `INFERRED`; symbol `UNKNOWN` |
| Ephemeral loudspeaker | Redis Pub/Sub broadcasts to connected listeners | `01:27-30`, `05:32-40` | Never use as sole safety ledger; persist or stream critical events | `VERIFIED-EXTERNAL`; symbol `UNKNOWN` |
| Outbox/backpack | Offline events wait locally for reconnection | `02:42-45` | Stable IDs, priorities, dedupe, poison-event handling | Proposed; symbol `UNKNOWN` |
| Model advisory | A ranked recommendation, not authority | `04:33-49` | Feature/version provenance, confidence, fallback, human override | Proposed; symbol `UNKNOWN` |
| Black-box recorder | Immutable operational accountability | `01:92-95`, `05:120-123` | Append-only audit with actor, cause, correlation, and redaction | Proposed; symbol `UNKNOWN` |

The mandatory next-stage rule is: do not translate these anchors into class names, endpoint paths, table schemas, or package imports until architecture records are evaluated and accepted.

---

# 8. Stack-Specific Idioms, Runtime Mechanics, and Modernity Check

## 8.1 Proposed execution mechanics

### Mobile / device

1. Flutter presentation and Riverpod controllers would call domain use cases/repositories rather than raw HTTP clients.
2. Foreground WebSockets can carry active-trip/bidding events, but reconnection requires resume cursors or state re-fetch; a socket itself is not a ledger.
3. Android location requires explicit permissions, foreground-service declarations/notification, and modern OS policy handling. iOS background-location behavior is not specified in Genesis and remains `UNKNOWN`.
4. Hive can buffer events, but secure token storage and event encryption are separate concerns.
5. FCM is wake-up/notification infrastructure, not guaranteed immediate safety delivery.

### Backend / runtime

1. Nginx terminates TLS and forwards HTTP/WebSocket traffic.
2. Uvicorn translates network traffic into ASGI events; FastAPI/Starlette route and validate ingress.
3. Nonblocking database/network operations yield to the Python event loop; DEAP, training, heavy geospatial transformations, and other CPU work must not execute on that loop.
4. SQLAlchemy async/`asyncpg` would coordinate PostgreSQL/PostGIS transactions; seat allocation requires an atomic state transition, not merely a client-side availability count.
5. Celery workers isolate CPU/batch work. Retried tasks imply duplicate execution is possible, so assignment and notification effects must be idempotent (`INFERRED`).
6. Redis can cache current location and fan out updates. PostgreSQL/object storage are the implied durable stores; exact telemetry retention is `UNKNOWN`.

## 8.2 Official-source checks

| Claim checked | Official evidence | Review conclusion |
|---|---|---|
| Redis Pub/Sub reliability | Redis documents **at-most-once** delivery; a message missed due to error/disconnect is permanently lost. <https://redis.io/docs/latest/develop/pubsub/> | Suitable for ephemeral fan-out, insufficient alone for SOS/anomaly workflows |
| Cookie security | OWASP says browsers auto-send cookies, SameSite is defense in depth, cookie-authenticated apps need CSRF analysis, and XSS can defeat CSRF mitigations. <https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet> | `HttpOnly`/`SameSite=Strict` does not make the portal “immune” to XSS; CSRF and XSS controls remain required |
| Android background location | Android requires critical/obvious use, relevant permissions, and warns that background updates can be limited to a few times per hour on Android 8+ absent the appropriate foreground pattern. <https://developer.android.com/develop/sensors-and-location/location/background> | The driver-tracking concept is plausible but “guaranteed” pings are not; permission/policy/device testing is mandatory |
| FCM high priority | Firebase says it **attempts** immediate delivery, grants limited processing, may produce delayed/missing notifications, and can deprioritize misuse. <https://firebase.google.com/docs/cloud-messaging/android/message-priority> | Do not claim Doze bypass or delivery guarantees; include visible notification, acknowledgment and fallback semantics |
| PostGIS proximity | `ST_DWithin` can use available spatial indexes via a bounding-box comparison, but geometry units depend on SRID and inputs need compatible coordinate systems. <https://postgis.net/docs/ST_DWithin.html> | PostGIS is technically aligned with corridor queries; “microseconds” and “sub-10ms” remain unverified load-dependent targets |
| FastAPI WebSockets | FastAPI supports dependency/cookie/query handling and notes an in-memory connection list only works in one process; external backplanes are needed for multi-process operation. <https://fastapi.tiangolo.com/advanced/websockets/> | A connection manager plus backplane is a reasonable proposal, but authentication, disconnect recovery, and durable state still need explicit design |

No package was installed, no version was inferred from product dependency files, and no live service was invoked.

---

# 9. Five Alternative Architecture Approaches

These are candidates for later ADR analysis, **not recommendations or decisions**.

| # | Approach | Advantages | Costs / risks | Appropriate if |
|---|---|---|---|---|
| 1 | Mobile prototype with managed Firebase backend and Cloud Functions | Fastest path to auth, push, sync, and demonstration; low operations burden | Weak fit for PostGIS-heavy queries and Python optimization; vendor coupling; complex consistency for assignments | The primary goal is a narrow prototype and advanced optimization is deferred |
| 2 | FastAPI modular monolith + PostgreSQL/PostGIS + Redis/Celery (Genesis candidate) | One Python domain/runtime for APIs and ML; transactional relational core; strong geospatial support; manageable for two developers | Broad operational footprint; Redis/Celery semantics need care; single VPS resource contention; many dependencies | Scope is controlled and boundaries remain modular without distributed-service overhead |
| 3 | Modular monolith with PostgreSQL jobs/outbox and minimal Redis | Fewer moving parts; durable events and transactions colocated; easier local recovery | Less real-time fan-out throughput; background scheduling/queues need disciplined database patterns | Reliability/simplicity matter more than very high telemetry scale |
| 4 | Event-driven microservices with durable broker | Independent scaling and failure isolation for telemetry, matching, notifications, and safety | Excessive deployment, observability, schema, and consistency complexity for a two-person FYP team | Scale/team boundaries justify distributed ownership later |
| 5 | Simulation-first research prototype with recorded trajectories and operator console | Safely validates algorithms, state machines, and HCI without claiming public ride operations | Does not prove live mobile/background/network behavior; less market-complete | Academic evidence and risk reduction are prioritized before a real pilot |

The proposal began closest to an open client/server prototype; Genesis moves toward option 2. ADR governance requires 3–5 alternatives, native/platform primitives, honest rejection reasons, reversibility, current versions/CVEs/licenses, and human acceptance before implementation.

---

# 10. Production Rationale, Failure Modes, and Concept Grill

## 10.1 Why the emerging pattern is understandable

A modular monolith with a relational system of record is a rational candidate for a two-person team because recurring schedules, capacity, assignment, payment status, and audit require coordinated state transitions. PostGIS aligns with corridor/proximity work; separate workers protect the API event loop from CPU-heavy optimization; adapters can isolate maps, push, SMS, storage, identity, and wallet providers. However, rationality is not acceptance: cost, operational burden, licenses, versions, privacy, and exit strategies still require formal records.

## 10.2 Disaster failure modes if boundaries are cut

1. **Lost safety escalation:** anomaly is only published through Redis Pub/Sub; the dispatcher WebSocket reconnects after publication; no durable case exists; the alert is gone.
2. **Duplicate or conflicting assignment:** Celery retries after committing but before acknowledging; the same task reassigns a second driver or sends conflicting notifications because effects lack idempotency/version checks.
3. **Stale nightly roster:** the optimizer freezes at 8 PM; a rider skips at 9:45 PM; the driver route remains stale and another rider is denied capacity.
4. **Privilege forgery:** Firebase claims, internal role state, cookie JWTs, and WebSocket authentication are not unified; a stale “verified driver” or admin claim persists after revocation.
5. **Privacy breach:** a guardian share link or CNIC pre-signed URL is forwarded or logged without short expiry/revocation; precise trip or identity data is exposed.
6. **Model-induced exclusion:** synthetic data teaches a risk model that certain corridors, schedules, or user histories imply cancellation; the score silently reduces service without appeal, calibration, or drift monitoring.
7. **False safety assurance:** a 95% “accuracy” statement hides low recall on rare dangerous deviations; marketing/UI implies protection the system cannot guarantee.

## 10.3 Ten-point Concept Grill Battery

| Grill | Result for this review |
|---|---|
| 1. Analogy leak | Explicit: digital signals are delayed/noisy and do not provide a dispatcher's physical awareness or judgment. |
| 2. Zero-magic trace | §5 traces transport, authentication, validation, transaction, optimization, notification, and feedback without “the framework handles it.” Exact code remains `UNKNOWN`. |
| 3. Concurrency race | Last-seat booking, duplicate worker execution, late confirmation, competing reassignment, and out-of-order mobile events require atomic/versioned transitions. |
| 4. Partial failure | Critical cases include database commit before notification failure, assignment commit before worker retry, object upload before case creation, and model update during inference. Compensations are not yet specified. |
| 5. Space/time profile | Candidate filtering may approach `O(R×D)` without spatial/time indexes; GA cost is roughly population × generations × fitness cost; telemetry storage grows with vehicles × sample rate × duration. Exact capacity is `UNKNOWN`. |
| 6. Security seam | Highest-risk seams are identity exchange, cookie CSRF/XSS, WebSocket authorization, share links, CNIC storage, location spoofing, OTP abuse, and admin privilege/audit integrity. |
| 7. Ten-year-old test | Passed in §2 without presenting optimization or safety as magic. |
| 8. Modernity check | Official Redis, OWASP, Android, Firebase, PostGIS, and FastAPI sources were checked; several absolute Genesis claims were downgraded. Dependency versions remain `UNKNOWN`. |
| 9. Reversal vector | No technology has been accepted. Future adapters must permit replacing maps, push, storage, identity, wallet, and broker choices; schema/model rollback needs explicit ADR plans. |
| 10. Human alignment | Pending. This artifact is the checkpoint for human correction before architecture analysis; it does not self-approve the mental model. |

## 10.4 Analogy dictionary mapping

The most relevant skill-dictionary patterns are: **swappable adapters** for external maps/auth/notifications/storage/wallets; **idempotency keys** for offline replay and worker retries; **circuit breakers** for external providers; **backpressure** for telemetry; **dead-letter handling** for invalid queued events; **mutex/row locks** for capacity; **write-ahead/outbox thinking** for durable alerts; and **single source of truth** for ride/assignment state. These are conceptual lenses, not selected implementation patterns.

## 10.5 Stage 1 quality self-audit

- [x] Topology, sequence, and decision/failure diagrams included.
- [x] Physical analogy and breakdown boundary included.
- [x] Why/what/skip consequences documented.
- [x] Six abstraction tiers mapped without inventing source symbols.
- [x] Chronological execution trace included.
- [x] Evidence anchors mapped; unavailable product symbols marked `UNKNOWN`.
- [x] Mobile, ASGI, worker, database, WebSocket, Redis, and OS mechanics explained at proposal level.
- [x] Exactly five alternatives compared without selecting one.
- [x] Multiple concrete disasters documented.
- [x] All ten grill questions addressed.
- [x] Epistemic tiers distinguish repository evidence, proposal, external verification, inference, and unknowns.
- [x] Zero product code, Genesis, ADR, or design mutation.
- [x] Saved to the manifest-required artifact path.

---

# Alignment checkpoint

The evidence supports a shared **problem** and an increasingly detailed **candidate system**, but it does not support architecture approval. The next human checkpoint is:

> Does this proposal-versus-Genesis model correctly preserve SmartRide as a recurring commute orchestration product while treating safety delivery, identity, roster timing, privacy, payment custody, algorithm validation, and all technology selections as unresolved decision work?

Until that checkpoint and the required downstream artifacts/ADR sign-offs occur, no Genesis selection should be represented as accepted architecture and no product implementation should begin.
