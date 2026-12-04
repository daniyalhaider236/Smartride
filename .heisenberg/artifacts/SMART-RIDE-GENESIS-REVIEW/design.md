# Stage 2 Design Artifact — SmartRide Genesis Review

> **Task ID:** `SMART-RIDE-GENESIS-REVIEW`
> **Artifact:** `.heisenberg/artifacts/SMART-RIDE-GENESIS-REVIEW/design.md`
> **Skill ID:** `codebase-design`
> **Skill source:** `skills/core/codebase-design/SKILL.md`
> **Skill version:** `2.1.0` (skill front matter)
> **Registry mapping:** `.heisenberg/skills.json` → `codebase-design` → artifact `design.md`
> **Stage:** Stage 2 — Codebase Design (Rule 02)
> **Disposition:** **NOT AN APPROVAL.** This blueprint designs a repository that does not yet exist, from decisions that are **not yet accepted**. It authorises nothing.
> **Depends on:** `architecture-analysis.md` (§5.4 recommends Option 3), which itself depends on human ratification of D1–D23 + A1–A3.
> **Generated:** 2026-10-12

---

## 0. Receipt and scope

| Field | Recorded value |
|---|---|
| Active task | `SMART-RIDE-GENESIS-REVIEW` |
| Task type / status | `architecture` / `planned` |
| Artifact created | `design.md` |
| Product-code edits | **None** — Zero-Code Hard-Lock honoured |
| Implementation code emitted | **None.** This document contains paths, module responsibilities, interfaces, contracts, and invariants. It contains no function bodies, no JSX, no Dart widgets, no SQL DDL. |
| GrapeRoot | **Unavailable** (port 8080 closed; stale PID `4448`). Manifest sets `requires_graperoot: false`. Rule 02 LAW 5's `graph_impact` requirement is therefore **unsatisfiable** and is recorded as `UNKNOWN` rather than fabricated. |
| Policy validation | `python scripts/heisenberg_guard.py validate --workspace .` → `{"valid": true, "errors": [], "warnings": []}` |
| Git | **No `.git` exists.** Rollback procedures in §10 are adapted to this fact rather than quoting commands that cannot run. |
| Skill/metadata conflict | `codebase-design/SKILL.md` front matter lists `task_types: [feature, refactor, ui, algorithm]`, but the manifest (an `architecture` task) requires `design.md`. Per `understanding.md` C17, **the manifest and registry are the active authority**. Recorded, not silently reconciled. |

### Files in task scope — all seven inspected in full

1. `docs/genesis/README.md` 2. `docs/genesis/01-frontend-web-genesis.md` 3. `docs/genesis/02-mobile-app-genesis.md` 4. `docs/genesis/03-user-perspective-genesis.md` 5. `docs/genesis/04-ai-ml-integration-genesis.md` 6. `docs/genesis/05-system-backend-design-genesis.md` 7. `docs/genesis/06-ui-ux-hci-genesis.md`

### The governing constraint on this artifact

This is a **greenfield design**. There is no codebase to modify, no caller graph to measure, and no existing contract to preserve. Every path proposed below is `[NEW]`. The design is therefore presented in two layers:

- **§2–§3** — the intended end-state monorepo topology and the module-level seam design.
- **§4** — the explicit **decomposition** of that topology into atomic, ceiling-compliant leaf tasks, because the end state cannot legally be built in one task (§4.2).

**Every element of this design is conditional on the corresponding ADR being drafted and human-accepted** (Rule 03 LAW 1/2/10, Rule 02 LAW 17). If an ADR is rejected or amended, the affected blueprint rows become invalid and this artifact must be revised before implementation.

---

## 1. Current State Topology & Symbol Inventory

### 1.1 What exists today

A documentation-and-governance repository. **Zero product source files. Zero runtime. Zero tests. Zero dependency manifests. Zero git history.**

| Present | Absent |
|---|---|
| `AGENTS.md`, `core/rules/01–05`, `core/workflows/*` | `.git` (not version-controlled) |
| `docs/genesis/00–06`, `docs/SMARTRIDE_MASTER_GENESIS_SPECIFICATION.md` | `roadmap_wbs.md` |
| `docs/adr/ADR-INDEX.md` (**index only — 0 record files**) | Any `ADR-*`/`DDR-*`/`AIDR-*`/`FDR-*` record |
| `.heisenberg/*` (policy, skills, schemas, templates, task manifest, 2 artifacts) | `apps/`, `services/`, `packages/`, `src/` |
| `skills/`, `UItasteskills/` | `design-system/tokens.json` — **referenced by `config/workflow.json` and `project-profile.template.json`, does not exist** |
| `config/`, `scripts/`, `.agents/` | `.env.example`, `docker-compose.yml`, `pyproject.toml`, `pubspec.yaml`, `package.json` |
| `.dual-graph/` (stale daemon state from a prior session) | Any CI configuration (D20 requires GitHub Actions) |

### 1.2 Symbol inventory

```text
Verified product-code symbols:     0
Verified API routes:               0
Verified DTO / Pydantic schemas:   0
Verified DB tables / migrations:   0
Verified test files:               0
```

Per the skill's Discovery Invariants ("Zero Hallucinated Imports"), **no symbol name, import path, module, route, table, or package is asserted to exist.** None does. Every identifier in §3 is a *proposed* name, marked as `[NEW]`, and is not evidence of anything.

### 1.3 Before — current request flow

```mermaid
graph TD
    Dev["Developer / Agent"] --> Docs["docs/ · core/ · skills/<br/>(Markdown only)"]
    Dev --> Policy[".heisenberg/policy.json<br/>.heisenberg/skills.json"]
    Policy --> Guard["scripts/heisenberg_guard.py<br/>validate → valid:true"]
    Docs --> ADRIdx["docs/adr/ADR-INDEX.md<br/>9 rows, ALL PROPOSED, 0 record files"]
    Dev -.->|"BLOCKED by Rule 03 LAW 1/2/10<br/>and Rule 02 LAW 17"| Nothing["(no code path exists)"]
    Dev -.->|"UNREACHABLE"| GR[".dual-graph/<br/>stale PID 4448, port 8080 closed"]

    style Nothing fill:#2a0e0e,stroke:#7f1d1d,color:#fecaca
    style GR fill:#2a0e0e,stroke:#7f1d1d,color:#fecaca
    style ADRIdx fill:#2a220e,stroke:#7f5a1d,color:#fde68a
```

### 1.4 Verified assumptions established during reconnaissance

| # | Verified fact | Tier |
|---|---|---|
| 1 | Policy validator passes clean | `T1 VERIFIED-REPO` (command output) |
| 2 | All nine decision records are `PROPOSED`; none exists as a file | `T1 VERIFIED-REPO` |
| 3 | No git repository exists | `T1 VERIFIED-REPO` |
| 4 | GrapeRoot daemon is not listening on 8080 | `T1 VERIFIED-REPO` (socket probe) |
| 5 | The manifest requires `design.md` before edit even though the skill's front matter omits `architecture` from its task types | `T1 VERIFIED-REPO` |
| 6 | `design-system/tokens.json` is referenced by two config files but does not exist | `T1 VERIFIED-REPO` |
| 7 | No dependency manifest exists, so no version, licence, or CVE audit is possible | `T1 VERIFIED-REPO` |

---

## 2. Target Architecture & Seam Design

### 2.1 Topology — Option 3 as recommended

```mermaid
graph TD
    subgraph Clients["Client surfaces (proposed)"]
        Mobile["apps/mobile<br/>Flutter · Riverpod · role switch"]
        Portal["apps/web-admin<br/>Vite · React · TS · MapLibre<br/>(deferred to Mar 2027 per D8)"]
        Share["apps/web-admin (public route)<br/>expiring live-share view"]
    end

    subgraph Edge["Edge"]
        Nginx["infra/nginx<br/>TLS 1.3 · /api · /ws · /"]
    end

    subgraph API["services/backend — FastAPI modular monolith"]
        Routers["api/ (routers, schemas)"]
        Domain["domain modules"]
        Ports["adapters/ (ports)"]
    end

    subgraph Worker["services/backend (worker entrypoint) — A3-mandated container"]
        Sched["APScheduler<br/>20:00 provisional · 22:15 final (D10)"]
        Pool["ProcessPoolExecutor<br/>GA + batch scoring"]
    end

    subgraph Data["Persistence"]
        PG[("PostgreSQL 16 + PostGIS<br/>SYSTEM OF RECORD<br/>seats · assignments · safety · audit")]
        Outbox[("outbox<br/>durable events BEFORE fan-out<br/>D16 / A1")]
        Redis[("Redis — DEFERRED<br/>behind IPositionStore / IRealtimeBus<br/>introduced only on measured need")]
    end

    subgraph External["External providers — all behind adapters"]
        Maps["Maps / Roads"]
        FCM["FCM"]
        SMS["SMS"]
        R2["Object storage (R2)"]
        IdP["Identity provider (OTP)"]
    end

    Mobile --> Nginx
    Portal --> Nginx
    Share --> Nginx
    Nginx --> Routers
    Routers --> Domain
    Domain --> Ports
    Domain --> PG
    Domain --> Outbox
    Domain -.->|"only via port"| Redis
    Outbox --> Sched
    Sched --> Pool
    Pool --> PG
    Ports --> Maps
    Ports --> FCM
    Ports --> SMS
    Ports --> R2
    Ports --> IdP

    style PG fill:#0e2a1a,stroke:#1d7f4a,color:#bbf7d0
    style Outbox fill:#0e2a1a,stroke:#1d7f4a,color:#bbf7d0
    style Redis fill:#2a220e,stroke:#7f5a1d,color:#fde68a
```

**Reading of the diagram.** Postgres holds every fact that must survive a crash. The outbox is written in the *same transaction* as the state change it announces, so "notification sent for a rolled-back assignment" and "safety event lost because a socket was down" are structurally impossible rather than merely unlikely. Redis appears dashed because it is **not part of the first build**.

### 2.2 Seam design — the ports

Every external dependency is quarantined behind a narrow interface, satisfying Rule 03 LAW 14 (Strangler Seam Adapter), Rule 02 LAW 12 (zero external SDK in domain logic), and making LAW 13's 6-month exit strategy executable.

| Port (interface) | Adapters | Why it exists |
|---|---|---|
| `IPositionStore` | `PostgresPositionStore` → *(later)* `RedisPositionStore` | Makes the Redis deferral a configuration change, not a rewrite. |
| `IRealtimeBus` | `PostgresNotifyBus` → *(later)* `RedisBus` | Lets fan-out upgrade without touching domain code. |
| `IRouteProvider` | `GoogleMapsAdapter` / `OfflineCorridorAdapter` | Road snapping and distance must never be on the safety critical path (D11). |
| `INotifier` | `FcmAdapter` / `SmsAdapter` / `ConsoleAdapter` | Local dev with zero credentials; delivery outcome is always recorded. |
| `IObjectStore` | `R2Adapter` / `LocalDiskAdapter` | CNIC/licence documents are testable without cloud credentials. |
| `IIdentityProvider` | `OtpProviderAdapter` / `TestOtpAdapter` | Billing-aware, whitelisted test codes (D12). |
| `IScheduler` | `ApschedulerRunner` | Isolates the D17/A3 decision so it can be revisited. |
| `IClock` | `SystemClock` / `FixedClock` | Event-time versus receipt-time logic is untestable without an injectable clock. **This port is not optional** — `cs-concepts.md` §3.6 makes event-time/sequence semantics a correctness requirement. |

**Adapter compliance rule (non-negotiable):** no domain module may import a vendor SDK. Enforceable by lint at Stage 4.

### 2.3 What is added, modified, removed, and deliberately unchanged

| Action | Subject |
|---|---|
| `[NEW]` | The entire monorepo: `apps/`, `services/`, `packages/`, `infra/`, `design-system/`, `tests/`, CI, dependency manifests |
| `[NEW]` | Ten decision record files under `docs/adr/` (see `architecture-analysis.md` §7.2) |
| `[NEW]` | `roadmap_wbs.md` (Rule 02 Protocol A; required by `devcycle.md` Step 5) |
| `[MODIFY]` | `docs/adr/ADR-INDEX.md` — status flips on acceptance; ADR-0004 summary corrected (C16); README/index FDR numbering reconciled (C15) |
| `[MODIFY]` | `.heisenberg/tasks/SMART-RIDE-GENESIS-REVIEW.json` — status transition after this artifact is accepted |
| `[DELETE]` | **Nothing.** |
| **Unchanged** | All seven Genesis files, `AGENTS.md`, `core/rules/*`, `core/workflows/*`, `.heisenberg/policy.json`, `.heisenberg/skills.json`, `.heisenberg/ui-workflow.json`, `understanding.md`, `cs-concepts.md` |

> **Protected artifacts:** `understanding.md` and `cs-concepts.md` are Stage-1/Stage-3 artifacts for this task. They must not be edited by this blueprint. Per `AGENTS.md`, a required artifact becomes *stale after a scoped code edit* until its receipt is refreshed — so when the first product-code task begins, both are re-evaluated under that task's manifest, not retro-edited here.

---

## 3. File-by-File Surgical Modification Blueprint

Every entry below is `[NEW]`. Each states **single responsibility, public surface, and consumers** — and **no implementation**. Line numbers are omitted because no file exists; per the skill's syntax reference, `[MODIFY]` entries would require them, and there are none.

### 3.1 Repository root

```text
[NEW] .gitignore
      Purpose: exclude .env, credentials, tokens, logs, build output, .dual-graph runtime state,
               and model artifacts from version control.
      Consumers: git.
      Note: .dual-graph/ currently contains a stale PID file and daemon logs. Decide explicitly
            whether runtime state is committed; default position is NO.

[NEW] .env.example
      Purpose: enumerated environment variables with non-secret placeholders only.
      Required (per project-profile.template.json §8): DATABASE_URL, JWT_SECRET, REDIS_URL (optional
      if Redis is deferred), plus maps/FCM/SMS/R2/identity credentials.
      Invariant: zero real secrets. Rule 03 LAW 5; devcycle Step 28.

[NEW] docker-compose.yml
      Services: postgres (PostGIS image), api, worker, web-admin (phased), nginx (phased).
      Invariant: worker uses the SAME image as api with a different entrypoint (A3: the scheduler must
                 never live inside the API process).

[NEW] README.md
      Purpose: developer onboarding, the docker compose up path, and the current governance state
               (documents that all ADRs are PROPOSED until accepted).

[NEW] roadmap_wbs.md
      Purpose: Epics 1-5 and the leaf task ledger (Rule 02 Protocol A).
      Consumers: devcycle Step 5; every future task manifest.
      Blocking: required before any leaf task can be locked.

[NEW] .agents/state/current_task.md
      Purpose: the active leaf task pointer. Referenced by Rule 02 Protocol A step 3 and devcycle Step 5.
      Note: .agents/ currently holds hooks.json and rules/ but no state/ directory.
```

### 3.2 Decision records — `docs/adr/`

```text
[NEW] docs/adr/ADR-0001-core-stack.md
[NEW] docs/adr/ADR-0002-mobile-architecture.md
[NEW] docs/adr/ADR-0003-database-and-spatial.md          (DDR archetype)
[NEW] docs/adr/ADR-0004-web-admin-and-contracts.md
[NEW] docs/adr/ADR-0005-background-task-runner.md
[NEW] docs/adr/AIDR-0001-carpool-optimizer.md
[NEW] docs/adr/AIDR-0002-scoring-and-risk.md
[NEW] docs/adr/AIDR-0003-anomaly-engine.md
[NEW] docs/adr/FDR-0001-design-tokens-and-archetype.md
[NEW] docs/adr/FDR-0002-hci-standards-and-pact.md

      Common requirements for every record (Rule 03 LAW 3/4/12/13):
        - Canonical chassis: Status & Date · Context · Decision Drivers ·
          Considered Options (3-5) · Outcome & Rationale · Pros/Cons · 6-Month Exit Strategy.
        - Option 1 MUST be the native platform primitive (LAW 6).
        - Honest Rejection Ledger: an unvarnished technical reason per rejected candidate (LAW 4).
        - Live web research with currency tags and retrieval URLs (LAW 5).
        - Status remains PROPOSED until a human signs off (LAW 10).

      Consumers: every Stage 3 implementation task (Rule 02 LAW 17 gate).
      Blocking: YES - zero implementation may begin until each relevant record is ACCEPTED.
```

> **Critical note:** these ten files do not exist. `docs/adr/` currently contains only `ADR-INDEX.md`. The index rows are ledger entries, not decisions. This is the primary blocker on the critical path.

### 3.3 Contracts package

```text
[NEW] packages/contracts/openapi.json
      Purpose: the generated OpenAPI 3.x document emitted by FastAPI. SINGLE SOURCE OF TRUTH for
               every client/server shape (D6).
      Invariant: generated, never hand-edited. A CI diff check fails the build if regeneration
                 produces a change that was not committed (D20).

[NEW] packages/contracts/generated/typescript/
[NEW] packages/contracts/generated/dart/
      Purpose: mechanically generated clients and types.
      Invariant: generated output is committed (so drift is visible) and never edited by hand.
```

### 3.4 Backend — `services/backend/`

```text
[NEW] services/backend/pyproject.toml
      Purpose: dependency + tool configuration with PINNED versions.
      Blocking: cannot be written until the dependency ADRs are accepted -
                each dependency must cite its governing record (Rule 03 LAW 2).
      Flagged risk: the geospatial dependency tree may include copyleft components.
                    Rule 03 LAW 15 requires an explicit disposition or waiver.

[NEW] services/backend/app/main.py
      Responsibility: application factory, router registration, lifespan wiring, structured logging
                      bootstrap, correlation ID middleware.
      Must NOT contain: business logic, direct SDK imports, inline SQL.
      Consumers: uvicorn (api container).

[NEW] services/backend/app/worker.py
      Responsibility: worker entrypoint. Starts APScheduler only. Separate process from the API (A3).
      Must NOT contain: HTTP routes.
      Consumers: worker container.

[NEW] services/backend/app/api/                     (routers + request/response schemas)
      Proposed routers: auth · subscriptions · rides · assignments · bidding · telemetry ·
                        safety · admin · share(public)
      Invariant: routers translate transport <-> domain. They hold no business rules, and they
                 never expose ORM models directly (anti-pattern 11 - Leaky Domain Entity).
                 Thin DTOs are mandatory.

[NEW] services/backend/app/domain/                  (business rules; zero vendor SDK imports)
      Proposed modules (aligned to cs-concepts.md §3.10):
        auth_identity/          identity linkage, roles, RBAC, verification state
        verification/           driver document review cases and decisions
        subscriptions_recurrence/  templates -> dated instances; the recurrence generator
        availability_matching/  hard feasibility filter, then deterministic ranking
        carpool_capacity/       capacity aggregate; THE seat-locking transaction boundary
        bidding_fares/          offer/counter/accept with optimistic versioning
        trips_telemetry/        telemetry validation, event-time ordering, live cursor
        safety_incidents/       anomaly + SOS state machines; DURABLE-FIRST
        notifications/          outbox consumption and delivery attempts
        experiments_ml/         shadow-mode models and evaluation only
      Invariants:
        - capacity is a PREDICATE gate, never a score weight.
        - safety module persists BEFORE any fan-out (D16/A1).
        - experiments_ml is depended upon by NOTHING in the critical path.

[NEW] services/backend/app/adapters/                (ports + concrete adapters)
      Contains every vendor integration listed in §2.2.
      Invariant: the ONLY place a vendor SDK may be imported.

[NEW] services/backend/app/infra/                   (db session, migrations wiring, outbox relay)
```

### 3.5 Database

```text
[NEW] services/backend/migrations/                  (Alembic, versioned)
      Invariant: every migration has a tested down-migration (Rule 03 LAW 12 / Golden Law 2).
      Invariant: expand-contract only. No direct renames or drops (Golden Law 1).
      Invariant: CREATE INDEX CONCURRENTLY for spatial indexes on live tables.

      Required schema invariants (from cs-concepts.md §3.5, enforceable as constraints):
        - unique (subscription_id, service_date, leg)         recurrence idempotency
        - unique active seat reservation per ride instance
        - unique active assignment per ride instance
        - CHECK 0 <= active_seats <= vehicle_capacity
        - event_time vs received_at stored separately (never conflated)
        - sensitive_access_log is append-only

      Spatial correctness rule (non-negotiable):
        - Never buffer EPSG:4326 by a metre value. Transform to a metric CRS or use a verified
          geography operation. Unit errors here silently break anomaly detection.

[NEW] scripts/seed_db.py
      Purpose: reproducible demo fixtures (Q5.16).
```

### 3.6 Worker / scheduling

```text
[NEW] services/backend/app/jobs/provisional_run.py
      Responsibility: 20:00 provisional assignment pass. Explicitly NOT binding (D10).
[NEW] services/backend/app/jobs/final_run.py
      Responsibility: 22:15 binding pass after the confirmation lock.
      REQUIRED BEHAVIOUR (see architecture-analysis.md §6.4, trigger R-1):
        on timeout/crash, fall back to the deterministic baseline roster and alert an operator.
        A silently-unrun binding run leaves riders unassigned - this is a correctness failure,
        not a reliability nuisance.
[NEW] services/backend/app/jobs/batch_scoring.py
      Responsibility: nightly model scoring in shadow mode; writes predictions, changes no decisions.
[NEW] services/backend/app/jobs/outbox_relay.py
      Responsibility: drain the outbox; bounded retry with jitter; explicit dead-letter handling.
      NOTE: this file is where Golden Law 7 (Dead Letter Vault) is honoured or lost.
            See the open ADR-0005 question.
```

### 3.7 Mobile — `apps/mobile/`

```text
[NEW] apps/mobile/pubspec.yaml
      Blocking: pinned versions + plugin choice require ADR-0002 acceptance.
      Flagged (R1, verified 2026-10-12): apps targeting SDK 34 MUST declare the foreground service
      type. A missing declaration fails at runtime with MissingForegroundServiceTypeException.

[NEW] apps/mobile/lib/core/{network,theme,storage,error}/
[NEW] apps/mobile/lib/features/{auth,recurring_rides,bidding,tracking,safety,profile}/
      Invariant: feature-first structure (Q2.20) so the two developers do not collide.
      Invariant: tokens in platform secure storage; never in plain cache.
      Invariant: offline queue uses stable event IDs, priority lanes, and server-side dedupe.
                 Strict chronological replay must NOT let one poison event block a later SOS
                 (cs-concepts.md C13 / scenario 6).
```

### 3.8 Web admin — `apps/web-admin/`

```text
[NEW] apps/web-admin/package.json
[NEW] apps/web-admin/src/...
      Phasing: built AFTER the mobile + backend core loop (D8, March 2027). Present in the blueprint
               so contracts and tokens are designed once, not twice.
      Invariants: 100% design-token usage (zero raw hex, zero arbitrary px);
                  all 6 interactive states on every interactive element;
                  persistent alert queue with NEW -> ACKNOWLEDGED -> RESOLVED (D22).
```

### 3.9 Design system

```text
[NEW] design-system/tokens.json
      Purpose: the single token source of truth.
      NOTE: config/workflow.json AND config/project-profile.template.json ALREADY point at this
            path, and the file does not exist. The reference exists; the artifact does not.
      Blocking: required before any UI task (ui-workflow.json required_before_edit).

[NEW] design-system/backend-requirements.md
      Purpose: ZERO SILENT MOCKS ledger (Rule 02 LAW 9). Every field the UI needs but the API does
               not yet provide is recorded here.
```

### 3.10 Verification & CI

```text
[NEW] tests/                                       (pytest + async httpx + PostGIS testcontainers, D20)
[NEW] apps/mobile/integration_test/                (golden path: onboard -> subscribe -> confirm -> track)
[NEW] .github/workflows/ci.yml
      Required gates (D20):
        1. OpenAPI regeneration diff check  (enforces D6 mechanically)
        2. token/anti-slop lint             (enforces doc 06 Q6.20)
        3. contract + integration tests
        4. dependency-to-ADR mapping check  (Rule 03 LAW 19)
      Note: CI is the cross-agent enforcement boundary named in AGENTS.md.
```

---

## 4. Blast-Radius Analysis

### 4.1 GrapeRoot AST blast radius — unavailable

```text
graph_impact(changed_files = [<all [NEW] paths in §3>])
RESULT: UNKNOWN - GrapeRoot daemon unreachable (port 8080 closed; PID file 4448 is stale).

Structural fallback (verified by file inventory, T1 VERIFIED-REPO):
  Existing source files in blast radius : 0
  Existing callers impacted             : 0
  Existing importers impacted           : 0
  Existing tests impacted               : 0
  Impacted public contracts             : 0 (none published)
```

Rule 02 LAW 5 forbids guessing caller impact. No caller graph is presented, because **there is nothing to graph**. The zero above is a property of an empty repository, not an AST result.

### 4.2 **The scaffold violates the blast-radius ceiling and must be decomposed**

Two independent governance ceilings apply:

- **Rule 02 / `codebase-design` red flag 1:** a single leaf task must not touch **>5 files** or **>300 net lines**.
- **Golden Law 10:** no atomic PR may exceed the same bounds.

§3 enumerates **40+ distinct files**. A single "build the monorepo" task would therefore be **illegal under the workspace's own rules** — which is exactly the kind of silent violation that later presents as an unreviewable mega-commit.

**Proposed decomposition into atomic leaf tasks** (each ≤5 files; exact counts finalised in `roadmap_wbs.md`, which does not yet exist):

| Leaf task (proposed) | Scope | Files | Ceiling |
|---|---|---|---|
| **Task-1.1** Repository foundation | `.gitignore`, `.env.example`, `README.md`, git init, branch convention | 3–4 | ✅ |
| **Task-1.2** Container topology | `docker-compose.yml`, Postgres image config, API/worker entrypoint wiring | 3 | ✅ |
| **Task-1.3** Backend skeleton | `pyproject.toml`, `app/main.py`, `app/worker.py`, base config | 4 | ✅ |
| **Task-1.4** Contract pipeline | `packages/contracts/*` + the regeneration script | 3 | ✅ |
| **Task-1.5** Port interfaces | `app/adapters/` interfaces only (no concrete adapters) | 1 pkg | ✅ |
| **Task-1.6** DB baseline | Alembic scaffold + the first migration + PostGIS enablement | 3 | ✅ |
| **Task-1.7** CI gates | `.github/workflows/ci.yml` + ADR-mapping check | 2 | ✅ |
| **Task-1.8** Design tokens | `design-system/tokens.json` + `backend-requirements.md` | 2 | ✅ |
| **Task-2.x** Domain modules | **one module per task** (`auth_identity`, `subscriptions_recurrence`, …) | per-module | ✅ |

> **Architectural consequence:** Epic 1 and Epic 2 are in reality **8+ separate leaf tasks**, not two epics. `roadmap_wbs.md` must reflect this or the ceiling is violated on day one. This is the most immediately actionable output of this design artifact.

### 4.3 Dependency graph of the proposed topology

```mermaid
graph TD
    Contracts["packages/contracts<br/>(OpenAPI, generated clients)"] --> Web["apps/web-admin"]
    Contracts --> Mobile["apps/mobile"]
    API["services/backend/app/api"] --> Domain["services/backend/app/domain"]
    Domain --> Ports["services/backend/app/adapters<br/>(the ONLY vendor-SDK location)"]
    Domain --> Infra["services/backend/app/infra<br/>(db, outbox relay)"]
    WorkerEntry["app/worker.py"] --> Jobs["app/jobs"]
    Jobs --> Domain
    Tests["tests/"] --> API
    Tests --> Domain
    CI[".github/workflows/ci.yml"] --> Contracts
    CI --> Tests

    style Ports fill:#1e1b4b,stroke:#4c1d95,color:#ddd6fe
```

**Dependency direction invariant:** `api → domain → adapters`. **`domain` must never import from `api`**, and `domain` must never import a vendor SDK (Rule 02 LAW 12). A violation of either edge is a Stage-4 verification failure.

---

## 5. The 3-Tier Regression Risk Matrix

No code exists, so "regression" here means *risk introduced by building this design* — including the risk of building it on unratified decisions.

| Risk ID | Failure description | Severity | Impacted subsystem | Mitigation strategy |
|---|---|:---:|---|---|
| **R-01** | Implementation begins before ADRs are accepted; stack hard-lock violated; work invalidated | 🔴 High | Entire project | Hard gate: `docs/adr/` records must be `ACCEPTED` before Task-1.3 onward. Rule 02 LAW 17. |
| **R-02** | The 22:15 binding GA run silently fails; riders arrive at the morning with no assignment | 🔴 High | Assignment / scheduling | Trigger R-1: non-`completed` run outcome falls back to the deterministic roster **and** alerts. Must be designed, not assumed (ADR-0005 open question). |
| **R-03** | Safety event fanned out before durable persistence; alert lost on socket disconnect | 🔴 High | Safety / SOS | Outbox written in the same transaction as the incident row. Trigger S-1/S-2. Invariant tested explicitly. |
| **R-04** | `geopandas`/geospatial dependency tree carries copyleft incompatible with the project's distribution intent | 🔴 High | Backend / legal | Resolve the actual resolved dependency tree during ADR drafting; Rule 03 LAW 15 requires an explicit waiver if copyleft is unavoidable. `T4 INFERRED` — verify, do not assume. |
| **R-05** | Spatial unit error: a metre buffer applied to `EPSG:4326` degrees, silently disabling anomaly detection | 🔴 High | Telemetry / safety | Transform to a metric CRS or use a verified geography operation. Assert units in tests with known ground-truth distances. |
| **R-06** | Seat oversubscription under concurrent booking | 🔴 High | Capacity | `SELECT … FOR UPDATE` on the capacity row + a database CHECK constraint as final defence. Trigger C-1. |
| **R-07** | Scaffold built as one mega-task, violating the ≤5-file ceiling and producing an unreviewable change | 🟡 Medium | Governance / review | The §4.2 decomposition. Enforced by `.github/workflows/ci.yml` and the ≤5-file rule. |
| **R-08** | Android 14 `foregroundServiceType` not declared → runtime crash on target devices | 🟡 Medium | Mobile tracking | **R1-verified (2026-10-12):** declaration is mandatory for SDK 34. Address in ADR-0002 and in the manifest. |
| **R-09** | OEM battery killers (MIUI/ColorOS/Transsion) terminate tracking in the field while working in demo | 🟡 Medium | Mobile tracking | D15's in-app exemption screen + device-matrix testing. Behaviour is `UNKNOWN` until measured on real hardware. |
| **R-10** | Redis deferred indefinitely by inertia, so live fan-out is never revisited | 🟡 Medium | Realtime | Pin a concrete revisit trigger with numbers in ADR-0001 (e.g. measured p95 fan-out latency, or N concurrent sockets). Without a number, this deferral becomes avoidance. |
| **R-11** | `design-system/tokens.json` remains missing, blocking every UI task at its own gate | 🟡 Medium | UI / design system | Create in Task-1.8. Two config files already reference the path. |
| **R-12** | Generated-client drift: OpenAPI changes committed without regenerating clients | 🟡 Medium | Contracts | CI regeneration diff check (D6/D20). |
| **R-13** | Model promoted on synthetic-data performance and degrades live service | 🟡 Medium | ML | Shadow mode + preregistered promotion gates + deterministic fallback. `cs-concepts.md` §3.7. |
| **R-14** | `.dual-graph/` runtime state (stale PID, logs, index) committed to version control | 🟢 Low | Hygiene | `.gitignore` decision in Task-1.1. |
| **R-15** | `.env.example` drifts from the real variable set | 🟢 Low | Config | ADR/red-flag check: every new env var documented. |
| **R-16** | No git history exists, so no rollback rehearsal is possible before the first commit | 🟢 Low | Process | Task-1.1 includes `git init` **before** any other task. |

---

## 6. Contract Stability & SemVer Impact Check

### 6.1 SemVer classification

**MINOR (Additive) — greenfield.** There are no existing consumers, so no consumer can break. Rule 03 LAW 7 (blast-radius/SemVer shock) has nothing to assess. SemVer discipline becomes binding from the **first published contract (v0.1.0)**.

### 6.2 Contract surfaces

| Contract surface | Current shape | Proposed shape | Changed? | Breaking? | SemVer impact |
|---|---|:---:|:---:|:---:|---|
| Public REST API | Does not exist | `/api/v1/...` (versioned from day one) | Yes | N/A | MINOR (new) |
| `packages/contracts/openapi.json` | Does not exist | Generated artefact | Yes | N/A | MINOR (new) |
| Error envelope | Not implemented | `{success, error:{code,message,details,timestamp}}` (Q5.14) | Yes | N/A | Design decision — **note it differs from `project-profile.template.json` §5, which also specifies `meta:{timestamp,request_id}`.** Reconcile before adoption. |
| WebSocket event schema | Does not exist | To be defined; must carry `event_id` for dedupe | Yes | N/A | MINOR (new) |
| DB schema | Does not exist | §3.5 constraints | Yes | N/A | MINOR (new) |
| `design-system/tokens.json` | **Referenced but absent** | Token set | Yes | N/A | MINOR (new) |
| Dart / TS generated clients | Do not exist | Generated | Yes | N/A | MINOR (new) |

### 6.3 Two contract inconsistencies to resolve before implementation

1. **Error envelope mismatch.** Q5.14 defines `{success, error{…}}`; `project-profile.template.json` §5 defines `{success, data, error{…}, meta{timestamp, request_id}}`. **These are different contracts.** Pick one in ADR-0004 — this is exactly the "two sources disagree on a machine-readable shape" class of defect that becomes a client-generated bug.
2. **Request ID naming.** `project-profile.template.json` uses `meta.request_id`; `config/workflow.json` and doc 05 Q5.15 use `X-Correlation-ID`. Define whether these are the same value, related, or distinct. Log correlation depends on the answer.

### 6.4 Expand-Contract plan (mandatory for all future schema change)

```text
Every schema evolution follows three releases - never one:
  Phase 1 EXPAND    : add nullable column / new table; old code unaffected. Deploy.
  Phase 2 TRANSITION: dual-write; backfill; switch reads. Deploy.
  Phase 3 CONTRACT  : stop writing old; drop deprecated column. Deploy.
Invariants: never rename directly; every up-migration has a tested down-migration;
            CREATE INDEX CONCURRENTLY on live spatial columns.
```

---

## 7. Non-Functional Telemetry & Operational Impact

### 7.1 Budgets to be established (targets, not measurements)

| Concern | Target | Status / protocol |
|---|---|---|
| Anomaly evaluation per sample | `< 50 ms` (Genesis) | `T5 UNKNOWN` — benchmark on target hardware; report a distribution. |
| Scoring, 20 candidates | `< 150 ms` | `T5 UNKNOWN` — include DB round-trips in the measurement. |
| Binding GA run | `< 3.0 s` at `P=100, G=50` | `T5 UNKNOWN` — must state the rider/vehicle count it holds for. |
| API p95/p99 | Not established | Establish baseline in CI before pre-registering rollback thresholds. |
| Memory ceiling per container | `< 80%` of limit sustained | Enforced by trigger M-1. |
| Telemetry ingest (computed) | ~3.3 samples/s @ 10 vehicles; ~100/s @ 100 vehicles | `T4 INFERRED` from `cs-concepts.md` §3.6 — derived, not measured. |
| Booking interaction | `KLM < 2.0 s` | Derive via `task-modeling-goms-klm`; validate empirically. |

### 7.2 Telemetry additions

The metric, trace, and audit surface is specified in `architecture-analysis.md` §6.3 and is **not duplicated here**. The single most important operational signal for this system is:

```text
smartride_outbox_backlog_depth
```

If that number is zero, the safety and notification paths are keeping up. If it is non-zero while SOS incidents are open, the system is failing at the thing it most needs to get right (trigger S-1).

### 7.3 Connection-pool and resource impact

- Postgres is the only stateful dependency in the first build; **no additional Redis connections** while Redis is deferred.
- The worker container holds its own pool, sized independently of the API's, so a long GA run cannot starve request handling.
- CPU-heavy GA and batch scoring execute in a `ProcessPoolExecutor` **inside the worker container** — never in the API process (A3).

---

## 8. Security, Sanitization & PII Guardrails

| Guardrail | Requirement |
|---|---|
| **Zero secrets leakage** | Tokens, OTP codes, CNIC values, document URLs, and precise home coordinates are excluded from logs, `repr()`, Pydantic serialisation, error envelopes, and analytics. `.gitignore` covers `.env*`. |
| **Least privilege on sensitive documents** | CNIC/licence access restricted to verification roles; every admin read written to append-only `sensitive_access_log` (D9/D22). |
| **Untrusted input armour** | All ingress validated at the FastAPI/Pydantic boundary. No raw client value reaches SQL (parameterised only), the filesystem, or a redirect. |
| **Upload safety** | Content-type allow-list, size ceilings, randomised object keys, private buckets, short-lived signed URLs, streamed — never buffered whole (Golden Law 4). |
| **AuthZ on every object** | Knowing a ride/document ID never grants access. Enforced in the domain layer, not only at the router. |
| **Live-share links** | High-entropy, single-ride scope, short expiry, revocable, excluded from referrers and third-party scripts, access logged. |
| **WebSocket authorization** | Authenticated, revalidated on expiry, authorised per channel. |
| **Gender-field shielding** | Raw gender/CNIC never exposed to other clients. Filtering enforced at the database/API layer, not in the UI (Q2.12, D9). |
| **Rate limits** | Separate limits for telemetry, bidding, OTP, and uploads (Q5.12). |
| **CSRF / XSS** | `HttpOnly` + `SameSite` cookies are **defence in depth, not immunity** (contradiction C7). CSP, output encoding, and CSRF tokens required. |
| **Privacy by design** | For the FYP demo, **synthetic or redacted identity documents are safer than real CNIC data.** Retention and deletion policy must be defined before any real document is stored. |

---

## 9. Stack-Specific Quality & Architectural Invariants

### 9.1 Python / FastAPI

- Zero blocking I/O inside `async def`. CPU-heavy work → worker container + process pool.
- Pydantic models immutable where they represent DTOs; ORM models never returned directly from a router.
- Dependency injection via `Depends(...)`, not module-level singletons (enables the test seams).
- No vendor SDK import outside `app/adapters/`.
- Every retry-capable endpoint accepts a scoped idempotency key.
- `event_time` and `received_at` stored separately; the live cursor never regresses.

### 9.2 Dart / Flutter

- Feature-first modules; shared domain models in `core/`.
- Tokens in platform secure storage; nothing sensitive in the plain cache.
- Offline queue: stable event IDs, priority lanes, server-side dedupe, poison-event handling — a stuck event must never block a later SOS.
- Android: foreground service type declared (R1); OEM exemption screen surfaced (D15).
- Every async surface implements the 4-stage state machine (`idle → loading → success → error`).
- Booking path honours the `KLM < 2.0 s` budget.

### 9.3 TypeScript / React

- Zero raw hex codes, zero arbitrary pixel values — 100% `design-system/tokens.json` (Vermeer gate).
- All six interactive states on every interactive element.
- `CLS = 0` with content-shaped skeletons.
- `prefers-reduced-motion` respected.
- Server state via TanStack Query; UI state via Zustand. No server state mirrored into `useState`.

### 9.4 Cross-cutting

- One API/error contract consumed by both clients (see §6.3 — resolve the two inconsistencies first).
- Every external provider behind a port (§2.2).
- Postgres is the sole system of record in the first build.
- Every dependency maps to an accepted decision record (Rule 03 LAW 19).

---

## 10. Fail-Safe Rollback Runbook & Recovery Procedures

> **Pre-condition:** no `.git` exists today, so the standard Layer-0 procedures **cannot run yet**. They become available after **Task-1.1**. Until then, the only recovery is manual file restoration.

### Layer 0 — Repository bootstrap (prerequisite, does not exist yet)

```powershell
# Task-1.1 ONLY. Establishes the recovery substrate for every later task.
git init
git checkout -b main
git add .gitignore .env.example README.md
git commit -m "chore(repo): [Task-1.1] initialise repository and ignore rules"
```

> **Warning:** initialise git **before** any other task. Until this exists, no rollback rehearsal is possible and Rule 02 LAW 18's branch protocol cannot be satisfied.

### Scenario A — Uncommitted working tree (< 30 seconds)

```powershell
git status -s          # inspect exactly what would be lost
git restore .          # discard tracked modifications
git clean -fd          # remove untracked new files
```

### Scenario B — Committed feature branch (< 2 minutes)

```powershell
git revert --no-edit HEAD     # preferred: preserves history, safe on shared branches
git status                    # confirm return to the parent state
python -m mypy services/backend/app   # static check on the reverted tree
```

### Scenario C — Decision-level rollback (the important one for this project)

The most consequential rollback here is **not code** — it is a rejected or amended decision.

```text
IF an ADR is rejected or amended in review:
  1. HALT all implementation tasks that depend on it (Rule 02 LAW 17).
  2. Update the affected record's status in docs/adr/ADR-INDEX.md.
  3. Revise the affected rows of THIS design artifact (§2, §3, §6).
  4. Obtain human re-approval of the revised design (Rule 02 LAW 7 / LAW 8).
  5. Only then resume implementation.
  Doorway cost: low RIGHT NOW (zero code exists).
                Rises steeply after Task-1.3. This is why ratification precedes code.
```

### Scenario D — Safety-path degradation (operational)

```text
TRIGGER: outbox backlog > 0 with open SOS incidents, or any SOS with durable_persist = false
ACTION : declare Sev1. Safety semantics take priority over availability.
         Serve degraded features; never degrade the durable incident path.
```

### Scenario E — Nightly binding run failure

```text
TRIGGER: final GA run outcome in {timeout, crashed, skipped}
ACTION : automatically commit the deterministic baseline roster (never leave riders unassigned),
         alert the operator, record the fallback reason, and open an incident for RCA.
```

**Estimated Time to Restore:** Layer 0/Scenario A ≈ 30 s · Scenario B ≈ 90 s · Scenario C = review-bound (turns, not seconds) · Scenario D/E = automated with operator notification.

---

## 11. The 15-Point Design Quality Verification Checklist

| # | Item | Status | Note |
|---|---|:---:|---|
| 1 | Zero implementation code | **PASS** | Paths, responsibilities, interfaces, invariants only. No bodies, no JSX, no widgets, no DDL. |
| 2 | Dual architecture visuals (Before/After) | **PASS** | §1.3 (before) and §2.1 (after). |
| 3 | Surgical file classification | **PASS** | Every entry `[NEW]`; `[DELETE]` explicitly empty; `[MODIFY]` limited to two governance files. |
| 4 | Exact symbol anchors (`file::symbol`) | **N/A** | No files exist, so no anchors can exist. Fabricating them would violate the Discovery Invariants. |
| 5 | Blast radius via `graph_impact` | **UNAVAILABLE** | Capability absent. Zero-caller result is a property of an empty repo, not a graph output. |
| 6 | 3-tier risk matrix | **PASS** | §5 — 16 risks, severity-classified, each with mitigation. |
| 7 | Contract stability audited | **PASS** | §6 — including two genuine internal contract contradictions found and flagged. |
| 8 | SemVer classified | **PASS** | MINOR (greenfield, zero consumers). |
| 9 | Expand-Contract schema discipline | **PASS** | §6.4. |
| 10 | Non-functional telemetry | **PASS** | §7 + referenced metric/trace/audit set. |
| 11 | Security & PII guardrails | **PASS** | §8 — including the synthetic-documents recommendation. |
| 12 | Stack invariants respected | **PASS** | §9, per language. |
| 13 | Single-command rollback | **PASS (conditional)** | §10 — Layer 0 must run first; today no git exists. |
| 14 | TTR calculated | **PASS** | §10. |
| 15 | Canonical artifact saved | **PASS** | `.heisenberg/artifacts/SMART-RIDE-GENESIS-REVIEW/design.md` |

**Honest result:** items 4 and 5 cannot pass, because the capabilities and the codebase they depend on do not exist. This is recorded rather than papered over.

---

## 12. Design Red Flags — self-audit against the 10

| # | Red flag | Status |
|---|---|---|
| 1 | Uncontained blast radius (>5 files / >300 lines per leaf task) | **FOUND AND CORRECTED** — §4.2 decomposes the scaffold into 8+ atomic tasks. |
| 2 | Untracked environment variables | **PASS** — `.env.example` is a Task-1.1 deliverable; red-flag check enforced later. |
| 3 | Leaky transport types into domain logic | **PASS** — §3.4 forbids routers' transport types entering `domain/`. |
| 4 | Synchronous I/O in async handlers | **PASS** — §9.1. |
| 5 | Direct renames / column drops | **PASS** — §6.4 expand-contract. |
| 6 | Hallucinated package dependencies | **PASS** — no dependency is asserted to exist; versions are `UNKNOWN` pending ADR. |
| 7 | Breaking public contracts without versioning | **N/A** — no public contract exists. `/api/v1` versioning adopted pre-emptively. |
| 8 | Unsanitized input ingestion | **PASS** — §8. |
| 9 | Missing rollback runbook | **PASS** — §10, including the non-code decision rollback. |
| 10 | Silent mock substitution | **PASS (seam created)** — `design-system/backend-requirements.md` is the mandated ledger (Rule 02 LAW 9); the UI tasks that could violate this are not yet minted. |

---

## 13. Architectural Verification Stamp

```markdown
### Architectural Verification Stamp
- Design Reviewer            : Heisenberg Blueprint Architect (agent)
- GrapeRoot AST Verified     : NO — capability unavailable (port 8080 closed). Recorded as UNKNOWN.
- Blast Radius Status        : Zero existing files impacted (greenfield).
                               Ceiling VIOLATION found in the proposed scaffold and corrected
                               via decomposition into 8+ atomic leaf tasks (§4.2).
- SemVer Classification      : MINOR (no existing consumers); binding from v0.1.0.
- Rollback Runbook Tested    : NOT TESTED — no git repository exists yet. Layer 0 must run first.
- Contract Contradictions    : 2 found and flagged (§6.3) — error envelope shape; request-ID naming.
- Open Blockers              : 10 ADR records PROPOSED and non-existent; roadmap_wbs.md missing;
                               dependency versions/licences/CVEs unaudited.
- Next Stage Gate            : Stage 3 (Implementation) — BLOCKED pending human approval
                               of this blueprint AND human acceptance of the decision records.
```

```text
╔══════════════════════════════════════════════════════════════════════════╗
║               STAGE 2: CODEBASE DESIGN BLUEPRINT COMPLETE                ║
╠══════════════════════════════════════════════════════════════════════════╣
║ Task:         SMART-RIDE-GENESIS-REVIEW (architecture / planned)          ║
║ Artifact:     .heisenberg/artifacts/.../design.md                         ║
║ Files:        0 modified | ~40 new (decomposed into 8+ atomic tasks)      ║
║               0 deleted                                                   ║
║ Blast Radius: 0 existing files impacted (greenfield)                      ║
║ Rollback:     Layer 0 (git init) is a PREREQUISITE; TTR ~30-90s after     ║
╠══════════════════════════════════════════════════════════════════════════╣
║ BLUEPRINT GATE QUESTION:                                                  ║
║ "Do you approve this surgical file-by-file design blueprint — and do you  ║
║  accept the §4.2 decomposition that expands Epic 1-2 into 8+ atomic       ║
║  leaf tasks — before any implementation begins?"                          ║
╚══════════════════════════════════════════════════════════════════════════╝
```

### GrapeRoot memory logging — handover

```python
# SKIPPED — CAPABILITY UNAVAILABLE
graph_add_memory(
  type="design",
  content="Stage 2 design complete for SMART-RIDE-GENESIS-REVIEW. Blueprint in design.md. "
          "Greenfield: ~40 new files, 0 modified, 0 deleted. Key output: scaffold decomposed "
          "into 8+ atomic leaf tasks to satisfy the <=5-file ceiling. "
          "Blockers: 10 ADRs PROPOSED and unwritten; roadmap_wbs.md missing; no git.",
  tags=["task-SMART-RIDE-GENESIS-REVIEW", "stage-2", "design", "blueprint"]
)
# STATUS: NOT EXECUTED. GrapeRoot unreachable. No memory was written.
```

**Handover routing:** this is an architecture/backend design task, not a UI task, so The Extended Muses track (Rule 02 §3) is **not** triggered for this artifact. It will be triggered when the first `ui_surface` task is minted, at which point `.heisenberg/ui-workflow.json` becomes the routing authority — and it will require every HCI foundation skill plus Picasso, Escher, and Vermeer, with at most one style skill.
