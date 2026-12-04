# Architectural & QA/SRE Analysis — SmartRide Genesis Review

> **Task ID:** `SMART-RIDE-GENESIS-REVIEW`
> **Artifact:** `.heisenberg/artifacts/SMART-RIDE-GENESIS-REVIEW/architecture-analysis.md`
> **Skill ID:** `narrsistic-pluto`
> **Skill source:** `skills/core/narrsistic-pluto/SKILL.md`
> **Skill version:** `2.1.0` (skill front matter)
> **Registry mapping:** `.heisenberg/skills.json` → `narrsistic-pluto` → artifact `architecture-analysis.md`
> **Stage:** Narrsistic Pluto Gate (between Stage 1 and Stage 2 of Rule 02)
> **Disposition:** **NOT AN APPROVAL.** This artifact records an architectural *recommendation* for human decision. It does not accept any Genesis selection, does not accept any ADR, and does not authorise implementation.
> **Generated:** 2026-10-12

---

## 0. Receipt and scope

| Field | Recorded value |
|---|---|
| Active task | `SMART-RIDE-GENESIS-REVIEW` |
| Task type / status | `architecture` / `planned` |
| Task type skill set | `required_skill_sets.architecture` = `concept-to-code-bridge`, `narrsistic-pluto`, `codebase-design`, `cs-domain-learning`, `testing-verification` — matches the manifest exactly |
| Artifact created | `architecture-analysis.md` |
| Product-code edits | None |
| Genesis / ADR edits | None |
| GrapeRoot | **Unavailable.** PID file `.dual-graph/mcp_server.pid` records `4448`; nothing is listening on port 8080; the MCP probe failed (`Unable to connect to the remote server`). Manifest sets `requires_graperoot: false`. All graph-specific evidence is therefore `UNKNOWN`. |
| Policy validation | `python scripts/heisenberg_guard.py validate --workspace .` → `{"valid": true, "errors": [], "warnings": []}` |
| Git | **No `.git` directory exists.** The repository is not yet version-controlled, so the rollback runbooks in Rule 02 / `devcycle.md` Steps 2–4 are not yet executable. |
| Git-conflicting skill note | `codebase-design/SKILL.md` front matter lists `task_types: [feature, refactor, ui, algorithm]`, yet the active manifest (an `architecture` task) requires `design.md` in both `required_artifacts` and `required_before_edit`. Per the resolution already recorded in `understanding.md` (contradiction C17), **the manifest and registry are the active authority**; the skill is used because the manifest requires its artifact. |
| Numbering note | The skill's canonical filenames use a `task_X_Y_` prefix. The active manifest explicitly requires `architecture-analysis.md`, so the manifest-controlled name is used. |

### Files in task scope — all seven inspected in full

1. `docs/genesis/README.md`
2. `docs/genesis/01-frontend-web-genesis.md`
3. `docs/genesis/02-mobile-app-genesis.md`
4. `docs/genesis/03-user-perspective-genesis.md`
5. `docs/genesis/04-ai-ml-integration-genesis.md`
6. `docs/genesis/05-system-backend-design-genesis.md`
7. `docs/genesis/06-ui-ux-hci-genesis.md`

### Additional evidence inspected for this artifact

- `docs/SMARTRIDE_MASTER_GENESIS_SPECIFICATION.md` — read in full (all 120 questions, the stack matrix, the downstream traceability matrix).
- `docs/genesis/00-architect-recommendations.md` — read in full (recommended stack, D1–D23, amendments A1–A3).
- `docs/adr/ADR-INDEX.md` — read in full.
- `.heisenberg/tasks/SMART-RIDE-GENESIS-REVIEW.json`, `.heisenberg/policy.json`, `.heisenberg/skills.json`, `.heisenberg/ui-workflow.json`, `.heisenberg/schemas/receipt.schema.json`, `.heisenberg/schemas/task-manifest.schema.json`.
- `AGENTS.md`, `.agents/rules/heisenberg-core.md`, `.agents/hooks.json`.
- `core/rules/02-wbs-lifecycle.md` (v2.1.0), `core/rules/03-adr-governance.md` (v2.0.0).
- `core/workflows/devcycle.md` (v2.0.0) — the 30-step flight runbook.
- `config/workflow.json`, `config/project-profile.template.json`, `opencode.json`, `scripts/start-graperoot.ps1`.
- `.heisenberg/artifacts/SMART-RIDE-GENESIS-REVIEW/understanding.md` and `cs-concepts.md` (sibling Stage-1 artifacts).
- Live external research executed in this pass (see §5.3).

### Evidence tiers

| Tier | Meaning | Sources used here |
|---|---|---|
| **T1 — `VERIFIED-REPO`** | Directly inspected repository policy, manifest, Markdown, or command output | Seven Genesis files, master spec, architect synthesis, ADR index, rules, workflows, config, validator output |
| **T2 — `VERIFIED-PROPOSAL`** | Directly extracted from the supplied DOCX by the Stage-1 artifact pass; verifies what the proposal says, not that the system exists | `SmartRide (Final Version).docx`, as reported in `understanding.md` / `cs-concepts.md` (not re-extracted in this pass) |
| **T3 — `VERIFIED-EXTERNAL`** | Confirmed against official documentation with a retrievable URL | Six official sources carried from the 2026-09-28 pass; three research attempts in this pass (see §5.3) |
| **T4 — `INFERRED`** | Logical synthesis across sources; must be validated before implementation | Topology synthesis, contamination analysis, decomposition proposal |
| **T5 — `UNKNOWN`** | Not established by inspected evidence | All AST/graph facts, all implemented code, all measured performance, all dependency versions/CVEs |

**Standing warning:** a `VERIFIED` source statement may still describe only a *proposal*. The fact that a document selects FastAPI does not prove FastAPI is accepted, installed, implemented, or benchmarked.

---

## 1. Executive Summary & Recommendation

| Field | Value |
|---|---|
| **Recommended approach** | **Option 3 — Resource-Disciplined Modular Monolith** (§5.4) |
| **SemVer classification** | **MINOR (Additive) — greenfield, zero existing consumers.** No published contract, route, DTO, or schema exists, so no consumer can break. SemVer discipline binds from the **first released contract (v0.1.0)** onward, not before. |
| **Overall risk profile** | **MEDIUM-HIGH** — not from code-change risk (there is no code) but from **scope breadth versus a two-person team**, and from **unratified decisions currently wearing the language of settled ones**. |
| **Rollout strategy** | Phased and gated. Backend + mobile core loop first; status/alert surfaces early; dispatcher portal deferred to March 2027 per D8. Feature-flagged overlap between deterministic baseline and experimental ML (Rule 03-compatible "shadow" posture). |
| **Blast radius of this artifact** | **2 files created, 0 modified, 0 deleted.** Zero product code touched. |
| **Blocking condition for implementation** | **Nine decision records are `PROPOSED`; zero exist as files on disk.** Rule 03 LAW 1/2/10 and Rule 02 LAW 17 hard-block technology introduction until they are drafted **and human-accepted**. |

### 1.1 The single most important architectural finding

The Genesis suite is unusually well-reasoned, but **it is a decision catalogue that has not been ratified, and its own governance forbids treating it as ratified.** Two concrete consequences follow, and both are architecturally load-bearing:

1. **The ADR surface is empty.** `docs/adr/` contains exactly one file — `ADR-INDEX.md`. The nine indexed records (`ADR-0001…0004`, `ADR-0003` as DDR, `AIDR-0001…0003`, `FDR-0001…0002`) are **ledger rows only**. Rule 03 LAW 3 requires each to evaluate 3–5 competitive candidates with an honest rejection ledger and a 6-month exit strategy (LAW 4, LAW 12, LAW 13). None of that analysis exists yet.
2. **The stack pillars are all inside the Open Technology Hard-Lock.** Language runtime, API framework, database/ORM, auth/session strategy, state management, CSS framework, background worker/queue engine, and design-system primitives are each explicitly locked (Rule 03 LAW 1). Every one of them is currently unreconciled — so **every one of them currently hard-blocks Stage 3**.

### 1.2 What is genuinely strong and should survive review

These reflect real engineering judgement and are worth defending in the ADR pass rather than reopening:

- **`cs-concepts.md` already resolved the hardest correctness problem correctly.** Its "operational baseline vs. experimental AI track" table guarantees a demonstrable product exists even if every model underperforms. That is the correct way to keep an FYP research contribution from becoming a single point of failure.
- **The safety semantics are right.** Persist-before-fanout (D16/A1) correctly refuses to let Redis Pub/Sub's at-most-once delivery carry life-safety meaning, and the zero-action server-side SOS vector (A1) is the correct accessibility/incapacitation posture.
- **The timing contradiction was found and fixed** (D10: GA moved to 22:15 after the 22:00 skip deadline). The `cs-concepts.md` scenario-3 analysis ("nightly optimizer overwrites a skip") shows why the *original* 20:00 freeze was genuinely dangerous, not merely inconsistent.
- **The hard-constraint design is defensible.** Capacity and gender-eligibility as predicates that gate ranking — rather than weights inside a score — is the only formulation that cannot be gamed by a high rating.

---

## 2. Phase 0: Task Intake & Definition of Ready

### 2.1 Definition of Ready check

| Check | Status | Evidence / notes |
|---|---|---|
| WBS leaf-task anchor | **FAIL (by design)** | No `roadmap_wbs.md` exists and no `Task X.Y` exists. This task is a **pre-WBS review task**, not a leaf task. Consequence: this artifact cannot authorise a Stage-3 implementation — no valid `Task X.Y` identifier exists to attach it to. |
| Falsifiable acceptance criteria | **PARTIAL** | Domain 03 Q3.20 and the D19 metric set are genuinely falsifiable (`SUS ≥ 70`, `≥ 90%` on a "felt safer" Likert item, `< 5%` late-arrival rate, `KLM < 2.0 s` booking). But there are **no per-task acceptance criteria**, because there are no tasks. |
| Assumptions ledger | **PASS** | See §2.2. |
| Traceability anchor | **PARTIAL** | Traces to Genesis docs 01–06, the master specification, the architect synthesis, and the manifest — but not to an issue tracker, epic, or WBS item. |
| GrapeRoot capability | **NOT AVAILABLE** | Manifest sets `requires_graperoot: false`; daemon unreachable. Graph evidence is `UNKNOWN` throughout; portable path used. |

### 2.2 Assumptions ledger

| # | Assumption required to proceed | Status | Basis / required resolution |
|---|---|---|---|
| A1 | The two developers will ratify or amend D1–D23 + A1–A3 | **BLOCKED** | Human-only gate. Nothing downstream can be treated as stable until this happens. |
| A2 | The nine decision records will be drafted before any technology is introduced | **BLOCKED** | Rule 03 LAW 1/2/17. Cannot be satisfied by an agent alone (LAW 10 forbids self-acceptance). |
| A3 | A two-person team can carry mobile + web + backend + geospatial + ML + safety + ops to May 2027 | **UNKNOWN** | The Gantt exists; no effort model, velocity data, or risk buffer was evidenced. **This is the largest unvalidated assumption in the review.** |
| A4 | Synthetic trajectory data is adequate to validate the ML track | **INFERRED — INSUFFICIENT FOR PREDICTIVE CLAIMS** | `cs-concepts.md` §3.7 correctly establishes that simulator-trained models establish pipeline execution, not external validity. Shadow-mode on real consented beta data is the only defensible promotion path. |
| A5 | Android-first background tracking is acceptable for the demo and beta fleet | **INFERRED** | Consistent with D5 and the Lahore device landscape, but no target-device matrix or permission-behaviour test has been run. |
| A6 | A single 4 vCPU / 8 GB VPS can host Postgres + PostGIS + Redis + API + worker + portal | **UNKNOWN** | No load model exists. Even at the modest ingress `cs-concepts.md` computes (~3.3 samples/s at 10 vehicles; ~100 samples/s at 100 vehicles), PostGIS + DEAP + sklearn in one 8 GB box during a GA run is unmeasured. |
| A7 | Redis is required | **UNKNOWN — and challenged** | See §5. Redis is proposed for four distinct jobs (ephemeral position, pub/sub fan-out, token blacklist, rate limiting). None has a measured requirement behind it. |
| A8 | APScheduler + ProcessPoolExecutor is an adequate replacement for Celery | **INFERRED — NOT EXTERNALLY CONFIRMED** | A3 itself concedes "retry/observability parity with Celery is manual." See §5.3 — my external check **failed to confirm** this and the gap is real. |
| A9 | Domain identifiers, versions, and licences for every proposed dependency are known | **UNKNOWN** | No `pyproject.toml`, `pubspec.yaml`, or `package.json` exists. No dependency has been version-pinned, and no CVE or licence audit has been performed (Rule 03 LAW 5, LAW 8, LAW 15). |
| A10 | The interface exchange between Firebase identity and backend JWTs is specified | **UNKNOWN** | Contradiction C9 in `understanding.md` remains open. Not resolved by any delta. |

---

## 3. Phase 1: Architectural Compliance & Codebase Topology

### 3.1 GrapeRoot AST blast-radius — capability unavailable

Rule 02 LAW 5 forbids guessing caller impact and requires `graph_impact(changed_files=[...])`. The capability is absent, so the honest output is:

```text
graph_impact(target = <none: no product code exists>)
RESULT: UNKNOWN — GrapeRoot daemon unreachable (port 8080 closed; stale PID 4448).
FALLBACK  : repository file inventory + configuration reads (performed).
```

Because the repository contains **zero product source files**, there are also **zero callers, zero imports, and zero downstream consumers** to impact. The blast radius of *any* proposed code change is therefore trivially empty — this is a greenfield fact, not a graph result, and it is stated as such.

### 3.2 Actual current repository topology (`T1 VERIFIED-REPO`)

| Path | Contents | Nature |
|---|---|---|
| `AGENTS.md` | Portable agent contract | Governance |
| `docs/genesis/` | `README.md`, `00`–`06` | Stage 0 Genesis suite |
| `docs/` | `SMARTRIDE_MASTER_GENESIS_SPECIFICATION.md` | Consolidated 120-question spec |
| `docs/adr/` | `ADR-INDEX.md` **only** | Ledger with no records |
| `core/rules/` | Rules 01–05 | Governance |
| `core/workflows/` | `cold-start.md`, `devcycle.md`, `incident-rca.md` | Runbooks |
| `.heisenberg/` | `policy.json`, `skills.json`, `ui-workflow.json`, `schemas/`, `templates/`, `tasks/`, `artifacts/`, `receipts/` | Portable policy + task state |
| `skills/` | `core/` (6), `hci/` (10), `the-muses/` (3) | Skill bodies |
| `UItasteskills/` | 14 `SKILL.md` + `stitch-design-taste/DESIGN.md` | Style / UI skills |
| `config/` | `workflow.json`, `project-profile.template.json` | Configuration |
| `scripts/` | `heisenberg_guard.py`, `start-graperoot.ps1` | Tooling |
| `.agents/` | `hooks.json`, `rules/heisenberg-core.md`, `scripts/heisenberg_guard.py` | Hook wiring |
| `.dual-graph/` | `symbol_index.json`, `info_graph.json`, `chat_action_graph.json`, `context-store.json`, `retrieval_cache.json`, `mcp_*.log`, `mcp_server.pid` | **Stale GrapeRoot state from a previous session** |
| `SmartRide (Final Version).docx` | 1.8 MB proposal | Source material |
| **Absent** | `.git`, `apps/`, `services/`, `packages/`, `src/`, `design-system/`, `models/`, `roadmap_wbs.md`, `.env.example`, any dependency manifest | — |

**Reading of the topology:** this is a **documentation-and-governance repository with no executable surface**. `.dual-graph/` holding a symbol index while no source code exists is consistent with a daemon that was started, indexed nothing, and stopped — it is not evidence that any code was ever analysed.

### 3.3 Anti-pattern scan against the 12 documented pitfalls

Assessed against the *proposed* architecture, since no implementation exists to scan.

| # | Anti-pattern | Status in the Genesis proposal | Assessment |
|---|---|---|---|
| 1 | Distributed Monolith | **Not present** | Correctly rejected — modular monolith chosen over microservices (Q5.1). |
| 2 | Two-Phase Commit Trap | **Not present** | No cross-service distributed transactions proposed. |
| 3 | Accidental Shared Database | **Not present** | Single owner of the schema. |
| 4 | Unbounded Fan-Out | **AT RISK** | Dispatcher alert fan-out and backup-driver broadcast have no proposed bounded-concurrency or throttle mechanism. |
| 5 | **Cache-as-Database** | **AT RISK** | Redis is described as the live position store (`GEOADD`). `cs-concepts.md` §3.3 correctly constrains it to ephemeral state — but the Genesis wording ("keeps 1-second GPS pings off PostgreSQL disks") is close to treating Redis as the telemetry system of record. The design must state the durable tier explicitly. |
| 6 | Mega-Controller | **AT RISK** | The module list exists (`auth`, `subscriptions`, `carpool_optimizer`, `bidding`, `telemetry_anomalies`) but no layering rule (controller → service → repository) is stated. |
| 7 | Silent Error Swallowing | **Not assessed** | No code exists. |
| 8 | Premature Abstraction | **AT RISK** | A `ConnectionManager` + Redis backplane + adapter layers for a fleet of tens, before any measured need, is classic premature generality (D7 already flags this). |
| 9 | N+1 Query Cascade | **AT RISK** | Candidate filtering over riders × drivers without batched spatial queries is the natural naive implementation. |
| 10 | **Temporal Coupling** | **WAS PRESENT — FIXED** | The 20:00 GA freeze racing the 22:00 skip deadline was exactly this defect. D10 repairs it. Residual: the 45/30/20-minute reassignment timers (C11) still have no single declared owner. |
| 11 | Leaky Domain Entity | **AT RISK** | Q5.10 lists ORM-shaped entities; OpenAPI-first codegen (D6) will publish whatever the Pydantic models expose. DTO separation must be enforced. |
| 12 | Ghost Feature Flag | **Not present** | No flags yet; the risk arises after the ML shadow track ships. |

### 3.4 Supply-chain audit — status

Rule 03 LAW 5 (live research), LAW 8 (17-point audit), and LAW 15 (licence/copyleft) require per-dependency work. **This cannot be completed now**: no dependency manifest exists, so there is no candidate set to audit. Named-but-unversioned dependencies include `deap`, `scikit-learn`, `shapely`, `geopandas`, `numpy`, `pandas`, `joblib`, `apscheduler`, `slowapi`, `loguru`/`structlog`, `sqlalchemy`, `geoalchemy2`, `alembic`, `asyncpg`, `pytest`, `httpx`; and on the client side `flutter`, `riverpod`, `freezed`, `google_maps_flutter`, `hive_ce`, `flutter_secure_storage`, `web_socket_channel`, `flutter_local_notifications`, `vibration` (plugin choice explicitly deferred by D21), `maplibre-gl`, `react-map-gl`, `@tanstack/react-query`, `@tanstack/react-table`, `@tanstack/react-virtual`, `zustand`, `tailwindcss`, `shadcn/ui`, `radix-ui`, `react-hook-form`, `zod`, `playwright`, `vitest`.

**Licence note requiring attention:** `geopandas` and parts of the geospatial stack carry a dependency tree with copyleft components; Rule 03 LAW 15 blocks viral copyleft in proprietary SaaS absent an explicit waiver. This is a **real, checkable risk** that the dependency ADR must disposition. `T4 INFERRED` — must be verified against the resolved dependency tree, not assumed.

---

## 4. Phase 2: Systemic Defect Diagnostics & Incident RCA

**SKIPPED — correctly and deliberately.**

The skill's own CRITICAL RULE (§5) states: *"Execute Phase 2 ONLY if the task is a Bug Fix, Performance Regression, or Production Incident. Skip Phase 2 entirely for new greenfield features."*

There is no defect, no incident, no regression, and no running system. Applying 5-Whys or an Ishikawa fishbone here would manufacture a fault-activation chain for a fault that cannot exist — the exact "vibes" the Anti-Vibes Mandate prohibits.

> **Note for the record:** two *documentary* contradictions (the GA/skip timing race, and the ping-cadence mismatch) were previously analysed with RCA-style reasoning in `cs-concepts.md` §7 scenarios 1–6. That was appropriate Stage-1 concept work. They are **not** production incidents and are not re-cast as such here.

---

## 5. Phase 3: Multi-Pattern Solution Engineering

### 5.1 The decision actually at stake

The question is **not** "which framework". It is:

> *What is the minimum operational footprint that still satisfies the non-negotiable engineering constraints — ACID seat allocation, geospatial corridor queries, durable safety events, isolated CPU-heavy optimisation, and a defensible academic evaluation — for a two-person team with no operations staff?*

That framing is what makes Option 3 preferable to both the maximalist Genesis draft and the minimal viable prototype.

### 5.2 Five candidate approaches

---

#### Option 1 — **PostgreSQL-Native Primitive Stack** (platform primitive, per Rule 03 LAW 6)

**Concept.** Treat the database as the platform. PostGIS holds spatial truth; `pg_cron` (or a single in-process APScheduler) drives the nightly job; `LISTEN`/`NOTIFY` carries change fan-out; row locks and constraints carry all concurrency guarantees. No Redis, no broker, no second stateful service.

**Applied here.** One Postgres container, one API container, one worker container that shares the API image and differs only in entrypoint.

**Pros.** Fewest moving parts of any option. One stateful system to back up, secure, and restore — which makes the D-rehearsed `pg_dump` restore rehearsal genuinely meaningful. No dual-write consistency problem between Postgres and Redis, which is the entire class of bug that the Transactional Outbox pattern exists to fix. Cheapest to run and easiest to defend to an examiner.

**Honest rejection reason.** `LISTEN`/`NOTIFY` is not a durable event log — it is at-most-once, exactly like the Redis pub/sub it replaces, so it solves nothing for the safety path and must sit behind the outbox anyway. It also couples job scheduling to the database instance, so the worker container cannot be scaled or restarted independently, and it pushes live-position write volume onto the same instance that must stay responsive for seat allocation during the morning peak. It is the right *direction* but the wrong *ceiling*.

**Currency tag.** `T5 UNKNOWN` — no external verification performed this pass; `pg_cron` and `LISTEN`/`NOTIFY` delivery semantics must be checked against current PostgreSQL 16 documentation during ADR drafting.

---

#### Option 2 — **Genesis Candidate As Drafted** (full stack: FastAPI + PostGIS + Redis + Celery)

**Concept.** Implement the Genesis suite exactly as written: modular monolith + PostgreSQL/PostGIS + Redis (GEOADD/GEOSEARCH + Pub/Sub + blacklist + rate limiting) + **Celery + Beat** workers + R2 + Nginx on one VPS.

**Applied here.** Directly matches docs 01–06 as originally drafted.

**Pros.** Maximum alignment with the already-written 120-question suite — zero rework of the Genesis documents. Every subsystem lands on the most widely documented, most searchable, community-standard choice, which matters a great deal when a two-person team must debug alone at 2 a.m. Celery brings mature retry, backoff, routing, and monitoring semantics that A3 admits APScheduler loses.

**Honest rejection reason.** **This option is internally inconsistent with the architect's own Round 2 decisions.** It still contains Celery, which D17/A3 explicitly replaces. The version on paper is therefore a stack that the synthesis has already moved away from — implementing it as drafted would contradict the recorded deltas. Separately, it introduces four Redis responsibilities and a broker before any of them has a measured requirement, which is the premature-infrastructure trap that D7 already identified for the WebSocket backplane.

**Currency tag.** `T1 VERIFIED-REPO` — this is a faithful description of `05` as drafted; `T4 INFERRED` on the supersession argument.

---

#### Option 3 — **Resource-Disciplined Modular Monolith** ← **RECOMMENDED**

**Concept.** Postgres/PostGIS remains the single system of record. One API container (FastAPI) plus **one dedicated worker container** running APScheduler + `ProcessPoolExecutor` (D17/A3, honouring A3's container mandate). **Redis is deferred behind an interface adapter** and introduced only when a specific, measured need appears — with the durable event path (transactional outbox) built *first* so that safety semantics never depend on a broker's delivery guarantees. Every external provider (maps, FCM, SMS, object storage, identity) sits behind a narrow adapter.

**Applied here — the decisive moves, each traceable to existing evidence:**

1. **Build the outbox before the broker** (resolves anti-pattern 5, satisfies D16/A1, and makes `cs-concepts.md` §3.5 invariant 9 enforceable rather than aspirational).
2. **Redis becomes a measured decision, not a default.** `cs-concepts.md` §3.6 already computes ingress at ~3.3 samples/s for 10 vehicles. Postgres alone is demonstrably sufficient at that rate. Redis enters via `IPositionStore` only when measured fan-out latency or write amplification justifies it.
3. **The deterministic baseline ships first, unconditionally.** Per the `cs-concepts.md` §3.4 split: hard feasibility filters + explainable weighted rule score + greedy assignment + corridor anomaly + empirical ETA quantiles. This tier is fully demonstrable to an examiner with **zero ML risk**.
4. **The ML/GA track runs in shadow mode** against the same instances, with preregistered promotion gates (data quality, out-of-time performance, calibration, subgroup slices, baseline improvement, rollback) rather than a scalar `N` threshold transferring authority to a model.
5. **Celery's lost semantics are explicitly re-acquired or explicitly waived.** A3 concedes manual retry/observability parity — so the ADR must name what is *deliberately* given up (distributed workers, broker routing, Flower monitoring) versus what is *rebuilt* (bounded retry with jitter, DLQ equivalent, job run history table, alerting on missed runs).
6. **The scaffold is decomposed** into atomic leaf tasks under the ≤5-file / ≤300-line ceiling (§4 of `design.md`).

**Pros.** Satisfies every non-negotiable constraint while removing one stateful service, one dual-write consistency class, and one broker from the two-person operational surface. Keeps every future door open because Redis and each vendor sit behind an interface — which is also what makes Rule 03 LAW 13's 6-month exit strategy real rather than decorative. Directly reduces A3 risk (team capacity), the largest unvalidated assumption in the review.

**Honest rejection reason.** Deferring Redis means the live fan-out path will likely need rewriting once real concurrency arrives, and the adapter layer costs real indirection: a two-person team can absolutely lose more time maintaining needless seams than it saves. There is also a genuine **awkward middle** risk — keeping APScheduler's reduced semantics *and* paying for an adapter layer is worse than either extreme if the deferral decision is never re-visited on a schedule. Finally, "measured need" must be pinned to concrete numbers in the ADR, or this becomes deferral-as-avoidance.

**Currency tag.** `T4 INFERRED` — synthesis of `T1` repository evidence. The APScheduler-vs-Celery tradeoff is **not** externally confirmed (see §5.3).

---

#### Option 4 — **Event-Driven Microservices with a Durable Broker**

**Concept.** Separate services for telemetry ingestion, matching, notifications, and safety, each owning its data, coupled by a durable broker (Kafka/Redpanda/NATS JetStream).

**Pros.** Real independent scaling and failure isolation for telemetry versus booking. Durable log gives genuine replay for the safety path. Correct end-state architecture at a scale this project may theoretically reach.

**Honest rejection reason.** **Excessive for this team and this scale, and it multiplies the project's largest actual risk (A3, team capacity).** It requires service discovery, distributed tracing, schema evolution, per-service deployment, and distributed consistency reasoning — none of which a two-person FYP team can staff alongside mobile, web, geospatial, and ML work. It also manufactures the Distributed Monolith (anti-pattern 1) in practice, because every service would still be deployed in lockstep. `cs-concepts.md` already recommended against this.

**Currency tag.** `T1 VERIFIED-REPO` (rejection rationale consistent with `cs-concepts.md` §3.10).

---

#### Option 5 — **Simulation-First Research Prototype**

**Concept.** Build a discrete-event simulator over recorded/synthetic trajectories for every algorithm — GA grouping, scoring blend, no-show classifier, anomaly detection — plus an operator console for inspection. Defer all live mobile and network behaviour.

**Pros.** Safest possible path to the academic deliverable. Genuinely validates algorithm behaviour, state machines, and threshold choices in isolation, with reproducible seeds and identical-instance baselines (exactly what D23's greedy-insertion comparison requires). Zero live-safety exposure.

**Honest rejection reason.** **It does not demonstrate the product the proposal actually promised** — recurring real-world commuting with background GPS, OEM battery behaviour, network dropouts, and live dispatcher triage. It is also a false economy here: the highest-risk unknowns in this project are *environmental* (does background tracking survive MIUI/ColorOS; does FCM actually wake the device), and a simulator is structurally incapable of answering any of them.

**Currency tag.** `T1 VERIFIED-REPO`.

### 5.3 Live web research — results of this pass, reported honestly

The skill's §6.2 protocol requires live research with currency tagging. Three checks were executed on 2026-10-12. **One produced usable evidence, one produced nothing relevant, and one formally failed to confirm the claim under test.** All three results are reported as they actually came back.

| # | Target | Outcome | Evidence | Tag |
|---|---|---|---|---|
| R1 | Flutter foreground-service plugin and Android 14 foreground-service types | **SUCCESSFUL** | `pub.dev/flutter_background_service` states that apps targeting **SDK 34 must declare the foreground service type**; a linked GitHub issue documents the concrete failure mode `android.app.MissingForegroundServiceTypeException: Unable to create service id.flutter.flutter_background_service.BackgroundService`. | `T3 VERIFIED-EXTERNAL` (2026-10-12) |
| R2 | APScheduler is a scheduler, not a distributed queue (no worker pool, no built-in retry/DLQ) — the core of D17/A3 | **NOT CONFIRMED** | A five-source structured check returned **`unrelated` for all five sources**. Supporting snippets were seen in general search (`Celery` described as *"an asynchronous task queue/job queue based on distributed message passing"*; a 2026-01-10 commentary placing Celery in *"distributed task queues at scale"* while grouping APScheduler separately), but **no retrieved source confirmed the claim as stated**. | `T4 INFERRED — UNVERIFIED` |
| R3 | DEAP maintenance status / Python 3.12 compatibility | **PARTIAL** | The project was located and described as *"a novel evolutionary computation framework for rapid prototyping and testing of ideas… make algorithms explicit and data structures transparent"*. **No version, release date, maintenance cadence, or Python 3.12 compatibility datum was retrieved.** | `T5 UNKNOWN` for all currency questions |

#### What R2 means for the architecture — and it matters

A3 already concedes that *"retry/observability parity with Celery is manual."* My independent check **could not confirm the premise that APScheduler lacks these guarantees**, which cuts both ways and must not be smoothed over:

- If APScheduler genuinely lacks durable retry, job routing, and dead-letter semantics, then **D17/A3 silently prices in the loss of Golden Law 7** ("queues must never retry failed messages infinitely… poison messages must route to a DLQ"). A nightly GA that silently fails to run is worse than one that runs late, because nobody notices until riders have no assignments at 22:15.
- If APScheduler's `SQLAlchemyJobStore` and executor model actually do provide adequate durable persistence for this scale, then A3's "manual parity" framing is **too pessimistic** and needlessly concedes monitoring.

Either way, **this is not a fact the repository knows.** It is recorded as an open question the ADR must resolve:

> **New blocking question for ADR-0005:** *What exactly is lost by removing Celery, and what mechanism replaces a failed-forever nightly job — given that a silently-unrun 22:15 GA directly causes unassigned riders?*

This is the single highest-value finding of Phase 3, and it is a finding about the *decision record*, not about the code.

### 5.4 Recommendation

**Option 3 — Resource-Disciplined Modular Monolith**, with the six decisive moves enumerated in §5.2 and with R2 resolved inside `ADR-0005` before acceptance.

Rationale in one sentence: it is the only candidate that honours every **non-negotiable** engineering constraint (ACID seat allocation, PostGIS corridor queries, persist-before-fanout safety semantics, isolated CPU-heavy work, isolated stateful store) while actively reducing the assumption the review rates most likely to sink the project — a two-person team's capacity to operate it.

> This is a **recommendation for human decision**. It is not an acceptance, and it confers no permission to implement.

---

## 6. Phase 4: Comparative Trade-Off & QA Rigour Matrix

### 6.1 Master comparison scorecard

| Metric / criterion | **Opt 1: PG-Native** | **Opt 2: Genesis as drafted** | **Opt 3: Resource-disciplined** | **Opt 4: Microservices** | **Opt 5: Simulation-first** |
|---|:---:|:---:|:---:|:---:|:---:|
| Implementation effort (relative) | Low | High | Medium | Very high | Medium |
| Stateful services to operate | 1 | 3 (PG, Redis, broker) | 2 (PG, worker) | 5+ | 1 |
| Dual-write consistency classes | 0 | 2 | 0 (until Redis enters) | Many | 0 |
| Satisfies ACID seat allocation | Yes | Yes | Yes | Hard | N/A |
| Satisfies persist-before-fanout safety | Only via outbox | Yes (via D16) | **Yes (outbox built first)** | Yes | N/A |
| Isolates CPU-heavy GA from event loop | Partial (in-proc) | Yes | **Yes (A3 container)** | Yes | Yes |
| Celery retry/DLQ semantics retained | No | **Yes** | Partial — **must be re-established** | Yes | N/A |
| Live-fan-out ceiling before rework | Low | High | Medium | High | None |
| Demonstrates live mobile/GPS reality | Partial | Yes | **Yes** | Yes | **No** |
| Reproducible algorithm baselines (D23) | Yes | Yes | **Yes** | Yes | **Yes (best)** |
| Operational load on 2-person team | Lowest | High | **Low-Medium** | Unsustainable | Low |
| Academic defensibility | High | High | **High** | High | High |
| **Disposition** | Directionally right, wrong ceiling | **Rejected** — contradicts D17/A3 | **RECOMMENDED** | Rejected (over-engineered) | Rejected (does not deliver product) |

### 6.2 Residual risk to the SLO / error-budget posture

No production SLO exists and **no measured baseline exists**, so no honest error budget can be declared. The following are **targets to be measured**, explicitly not claims (`T5 UNKNOWN` until benchmarked):

| Proposed target (Genesis) | Status | Required measurement protocol |
|---|---|---|
| Anomaly check per ping `< 50 ms` | `UNKNOWN` | Benchmark on target hardware with labelled deviation scenarios; report distribution, not a point value. |
| Hybrid scoring, 20 candidates `< 150 ms` | `UNKNOWN` | Benchmark with realistic feature retrieval, including DB round-trips. |
| DEAP batch run `< 3.0 s` | `UNKNOWN` | Benchmark at declared `P=100, G=50` and state the rider/vehicle count it holds for. |
| Anomaly accuracy `≥ 95%` | `UNKNOWN — metric underspecified` | "Accuracy" is dominated by normal points (contradiction C18). Must report event-level sensitivity, false alarms per trip-hour, and detection delay instead. |
| Battery reduction `≈ 65%` | `UNKNOWN` | Requires on-device measurement across the OEM matrix. |
| Booking `KLM < 2.0 s` | Plausible but `UNKNOWN` | Derive from the GOMS/KLM model and validate with observed task times via `task-modeling-goms-klm`. |

### 6.3 Observability telemetry blueprint

Rule 02 LAW 14 places verification under the Zero Terminal Testing Policy; telemetry is the runtime counterpart. Proposed instrumentation, **subject to acceptance**:

```text
Metrics (names provisional, to be fixed by ADR):
  smartride_telemetry_ingest_total{status="accepted|rejected|duplicate|out_of_order"}
  smartride_telemetry_sample_age_seconds              (Histogram; staleness, not just arrival)
  smartride_anomaly_evaluations_total{outcome="normal|suspected|confirmed|cleared"}
  smartride_anomaly_false_alarm_ratio                 (the alert-fatigue guard)
  smartride_assignment_commit_total{result="committed|conflict|stale_snapshot"}
  smartride_ga_run_duration_seconds                   (Histogram, by run phase: provisional|final)
  smartride_ga_run_outcome_total{outcome="completed|timeout|crashed|skipped"}
  smartride_notification_dispatch_total{channel="fcm|sms|ws",status="sent|failed|dead_lettered"}
  smartride_outbox_backlog_depth                      (the single most important reliability signal)
  smartride_sos_incidents_total{state="created|acknowledged|escalated|resolved"}
  smartride_sos_time_to_acknowledge_seconds           (life-safety SLI)
  smartride_model_inference_total{model_version,decision_effect="advisory|none"}

Traces:
  span assignment.commit            attrs: ride_instance_id, snapshot_version, conflict
  span telemetry.evaluate_corridor  attrs: accuracy_m, distance_m, elapsed_event_time_s
  span safety.open_incident         attrs: incident_id, source="anomaly|sos", durable_before_fanout=true

Audit (append-only, never silently dropped):
  sensitive_access_log              every admin read of gender/CNIC fields (D9/D22)
  assignment_history                every reassignment with actor and reason
  notification_delivery_log         per-recipient outcome, so "we sent it" is falsifiable

Log-redaction rules (non-negotiable):
  NEVER log tokens, OTP codes, CNIC values, document URLs, or precise home coordinates.
  Correlation IDs (X-Correlation-ID) are logged; the sensitive payloads are not.
```

### 6.4 Automated rollback triggers — concrete thresholds

Vague rollback intentions are rejected by the skill. Because there is no baseline, each threshold is stated as a **pre-registered trigger to be calibrated against the first measured baseline** — the trigger *existence* is mandatory even where the number is provisional.

```text
SAFETY (highest severity — overrides everything)
  TRIGGER S-1: smartride_outbox_backlog_depth > 0 sustained 60s while SOS incidents are open
               → page; safety path degradation is a Sev1 regardless of cause.
  TRIGGER S-2: any SOS incident with durable_persist = false
               → immediate rollback; persist-before-fanout is a life-safety invariant.
  TRIGGER S-3: smartride_sos_time_to_acknowledge_seconds exceeds the declared dispatcher SLA
               → escalate; do not silently extend the SLA.

CORRECTNESS
  TRIGGER C-1: any confirmed seat oversubscription (active_seats > capacity)
               → immediate rollback; an ACID invariant violation is never acceptable.
  TRIGGER C-2: assignment commits with result="stale_snapshot" exceed a declared rate
               → halt the GA commit path and fall back to deterministic assignment.

RELIABILITY
  TRIGGER R-1: nightly final GA run outcome != "completed" (timeout|crashed|skipped)
               → automatic fallback to the deterministic baseline roster and an operator alert.
               Never leave riders unassigned because a batch job failed quietly.
  TRIGGER R-2: HTTP 5xx > 1.5% of traffic over a 2-minute window → rollback.
  TRIGGER R-3: P99 API latency > declared budget (baseline to be established) for 60s → rollback.

RESOURCE
  TRIGGER M-1: any container RSS > 80% of its limit for 30s → rollback/recycle.
  TRIGGER M-2: Postgres connection pool utilisation > 90% → shed non-critical load first.
```

### 6.5 The 10 Golden Laws of Rollout Safety — compliance posture

| Law | Posture for this project |
|---|---|
| 1. Expand-Contract | **Adopt.** Applies to every PostGIS/`telemetry_logs` evolution once implemented. |
| 2. Reversibility Invariant | **Adopt, with a caveat.** No git repository exists yet; `migrate_down()` discipline starts the moment Alembic is introduced. |
| 3. Shadow Traffic | **Adopt — and already aligned.** The ML track's shadow posture (§5.2 move 4) is this law applied to models. |
| 4. Bounded Memory | **Adopt.** Directly relevant: GPX/polyline parsing and CNIC image handling must stream, never `read()`. |
| 5. Idempotency Token | **Adopt.** Required for booking, bidding, telemetry batch upload, and offline-queue replay. `cs-concepts.md` §3.5 invariant 8 already states this. |
| 6. Circuit Breaker | **Adopt.** Mandatory for Google Maps/Roads, FCM, SMS, and R2 — all of which can hang. |
| 7. Dead Letter Vault | **AT RISK — see §5.3.** This is precisely the law that D17/A3 may have quietly vacated. Must be resolved in `ADR-0005`. |
| 8. Zero-Magic Seam | **Adopt.** Maps, FCM, SMS, R2, and identity sit behind adapters; domain logic imports none of them. |
| 9. Metric-Driven Promotion Gate | **Adopt.** Also governs promotion of the ML shadow track over the deterministic baseline. |
| 10. Blast-Radius Ceiling | **VIOLATED BY THE PROPOSED SCAFFOLD — see `design.md` §4.2.** The monorepo scaffold exceeds 5 files and must be decomposed into atomic leaf tasks. |

---

## 7. Phase 4.5: ADR Stubs & Governance Updates

### 7.1 Current ADR governance state — the critical gap

```text
docs/adr/ contents:  ADR-INDEX.md   ← one file
Indexed records:     9 rows, ALL status = PROPOSED
Record files on disk: 0
```

Rule 03 LAW 3 requires 3–5 competitive candidates per record; LAW 4 an honest rejection ledger; LAW 12 a canonical chassis; LAW 13 a 6-month exit strategy. **None of that analysis exists yet.** The index is a promise, not a decision.

### 7.2 ADR stubs (all `PROPOSED` — drafted only, never self-accepted)

Each stub below records the *disposition this analysis would recommend* so the human has a concrete proposal to accept, amend, or reject. **Status remains `PROPOSED` in every case**, per Rule 03 LAW 10.

| ID | Archetype | Title | Recommended disposition | Blocking open question |
|---|---|---|---|---|
| ADR-0001 | ADR | Core Technology Stack & Architecture Topology | Adopt **Option 3**, not the as-drafted stack | Redis deferral criteria; decomposition of the scaffold |
| ADR-0002 | ADR | Mobile Framework & State Architecture | Adopt Flutter + Riverpod 2 + Freezed (D5: Android-first, iOS best-effort) | `flutter_background_service` vs `flutter_foreground_task` (**R1 confirms an Android 14 `foregroundServiceType` requirement that must be met either way**) |
| ADR-0003 | DDR | Database Engine, Schema & Spatial Indexing | Adopt PostgreSQL 16 + PostGIS; GiST indexes; `SELECT … FOR UPDATE` seat locking | `geography` vs projected `geometry` (**unit-correctness trap: never buffer EPSG:4326 by "300 metres"**); retention/downsampling policy for `telemetry_logs` |
| ADR-0004 | ADR | Web Admin & Dispatcher Framework; OpenAPI Contract Pipeline | Adopt Vite + React + TS + MapLibre + TanStack; **fix the index summary** (it says "Next.js 14 / Vite React", contradiction C16) | Generated-client drift gate in CI (D6/D20) |
| ADR-0005 | ADR | Background Task Runner | **Adopt APScheduler + dedicated worker container — conditional on §5.3 R2 being resolved** | **What replaces Celery's retry, routing, DLQ, and missed-run alerting? What happens when the 22:15 GA silently does not run?** |
| AIDR-0001 | AIDR | Carpool Multi-Constraint Optimizer | Adopt DEAP GA **as the challenger**, greedy insertion as the operational baseline | Chromosome encodes *membership*, not pickup order or legs — a repair/feasibility-preserving operator design is still missing |
| AIDR-0002 | AIDR | Hybrid Driver Scoring & No-Show Risk | Adopt calibrated Logistic Regression as production scorer; RF as offline challenger (D2) | Promotion gates must be preregistered; `α(N)` must not transfer authority on sample count alone; fairness slices required |
| AIDR-0003 | AIDR | Spatio-Temporal Anomaly Engine | Adopt deterministic corridor geometry (no TFLite, D3) | Replace "3 consecutive pings" with **elapsed event time** (C5); add hysteresis and accuracy margin |
| FDR-0001 | FDR | Design Tokens & Visual Archetype | Adopt Ethereal Glass archetype; `design-system/tokens.json` as sole token source | **Note:** `config/workflow.json` and `project-profile.template.json` both already reference `design-system/tokens.json`, which does not yet exist |
| FDR-0002 | FDR | HCI Usability Standards & PACT Scoping | Adopt WCAG 2.2 AA, ≥48px targets, 6-state matrix | Must be reconciled with the `ui_surface` routes in `.heisenberg/ui-workflow.json` when the first UI task is minted |

### 7.3 Governance updates required

1. **Correct `ADR-INDEX.md`** — ADR-0004's summary ("Next.js 14 / Vite React") contradicts doc 01's Vite-SPA selection (C16), and the README's FDR numbering does not match the index (C15).
2. **Reconcile rule-reference drift** — several documents cite `ADR-0002`, `ADR-0003`, `ADR-0005`, and `FDR-0003`/`FDR-0004`, which do not all appear in the current index.
3. **Add Redis to the ADR surface.** It is a stateful service and a hard-locked pillar (background worker / queue engine adjacency); it currently rests on a Genesis selection alone.
4. **Add the OpenAPI codegen pipeline to the ADR surface** (D6) — it is a contract-authority decision, and it is the mechanical enforcement of "no validation drift".
5. **Record the missing WBS artifact** — `roadmap_wbs.md` is referenced by Rule 02 Protocol A and by `devcycle.md` Step 5, and does not exist. It must be created before any leaf task can be locked.

---

## 8. The 15-Point Sign-Off Checklist

| # | Item | Status | Note |
|---|---|:---:|---|
| 1 | Dual perspective (Architect + QA/SRE) | **PASS** | Structural topology plus failure-mode/SRE analysis throughout. |
| 2 | DoR verified — criteria falsifiable | **PARTIAL** | Domain-level metrics are falsifiable; no task-level criteria exist because no WBS exists. |
| 3 | Assumptions tagged; zero unverified `UNKNOWN` | **FAIL — INTENTIONALLY** | 10 ledger entries, 5 `UNKNOWN`/`BLOCKED`. Manufactured certainty would violate the evidence contract. |
| 4 | AST impact calculated via GrapeRoot | **N/A — UNAVAILABLE** | Capability absent; recorded as `UNKNOWN`, fallback path used. Zero product code exists, so true blast radius is empty. |
| 5 | SemVer classified | **PASS** | MINOR (greenfield, zero consumers); discipline binds from v0.1.0. |
| 6 | Supply-chain checked (CVE/licence/cadence) | **FAIL — DEFERRED** | No dependency manifest exists. `geopandas`/geospatial copyleft flagged for the ADR pass. |
| 7 | RCA executed (if defect) | **N/A — CORRECTLY SKIPPED** | Greenfield; no defect or incident exists. |
| 8 | Severity separated from blast radius | **PASS** | Safety, correctness, reliability, and resource triggers are separated in §6.4. |
| 9 | 3–5 approaches engineered | **PASS** | Five distinct candidates, including the mandated platform-primitive option. |
| 10 | Live web research | **PARTIAL — HONEST** | R1 succeeded; **R2 failed to confirm**; R3 partial. All three reported as they actually came back. |
| 11 | Honest rejection reasons | **PASS** | Every option carries an explicit rejection or limitation reason, including the recommended one. |
| 12 | Comparison scorecard | **PASS** | §6.1, 13 vectors × 5 options. |
| 13 | Concrete rollback triggers | **PASS (provisional)** | §6.4 pre-registers trigger *existence*; numeric calibration pending first baseline. |
| 14 | ADR stub generated | **PASS** | §7.2 — 10 record stubs consistent with the index. |
| 15 | Zero unsolicited tests | **PASS** | No test command executed; only the policy validator (`validate`), which is non-testing governance tooling required by `AGENTS.md`. |

**Gate result: the checklist does not pass clean.** Items 3, 6, and 10 are honestly open, and item 4 is unavailable. **This artifact must not be presented as a clean architectural sign-off.** It is a rigorous, decision-ready analysis with named open dependencies.

---

## 9. What This Artifact Does **Not** Do

Stated explicitly so it cannot be mistaken for a gate opening:

1. **It does not accept any Genesis selection or any ADR.** All ten decision records remain `PROPOSED`; Rule 03 LAW 10 reserves acceptance to a human.
2. **It does not authorise Stage 3 implementation.** Rule 02 LAW 7 locks code-writing until a Stage-2 design artifact is presented *and accepted by the user*.
3. **It does not create a WBS leaf task.** No `Task X.Y` exists, and Rule 02 LAW 1 forbids designing or editing code without stating an exact active leaf task ID.
4. **It does not satisfy the ADR precondition.** Rule 03 LAW 1/2 and Rule 02 LAW 17 halt any technology introduction while its record is pending.
5. **It does not resolve the five `UNKNOWN` assumptions** in §2.2 — it names them.
6. **It does not claim GrapeRoot analysis.** No `graph_impact`, `graph_neighbors`, or `graph_read` call was made or simulated.
7. **It does not validate any performance, accuracy, or battery claim.** All such Genesis figures are recorded as measurement targets, not results.

**What it does do:** it converts 120 drafted answers into a decision-ready architectural position with named open questions, a defensible recommendation, explicit failure-mode analysis, and an honest account of what remains unproven.

---

## 10. GrapeRoot Memory Logging & Handover

```python
# SKIPPED — CAPABILITY UNAVAILABLE
graph_add_memory(
  type="architecture",
  content="Narrsistic Pluto analysis complete for SMART-RIDE-GENESIS-REVIEW. "
          "Recommended Option 3 (Resource-Disciplined Modular Monolith). "
          "Blast radius: 0 product-code files (greenfield). SemVer: MINOR. "
          "Blocking: 9 ADRs PROPOSED with 0 record files on disk. "
          "Key finding: R2 could not confirm the APScheduler/Celery tradeoff (A3).",
  tags=["task-SMART-RIDE-GENESIS-REVIEW", "architect", "narrsistic-pluto", "sre", "adr"]
)
# STATUS: NOT EXECUTED. GrapeRoot is unreachable (port 8080 closed). No memory was written.
# Handover must be carried by the repository artifacts themselves.
```

```text
╔══════════════════════════════════════════════════════════════════════════╗
║               NARRSISTIC PLUTO ARCHITECTURAL SIGN-OFF                    ║
╠══════════════════════════════════════════════════════════════════════════╣
║ Task:         SMART-RIDE-GENESIS-REVIEW (architecture / planned)          ║
║ Analysis:     .heisenberg/artifacts/.../architecture-analysis.md          ║
║ Recommended:  Option 3 — Resource-Disciplined Modular Monolith            ║
║ Blast Radius: 2 files created, 0 product-code files (greenfield)          ║
║ SemVer:       MINOR (no existing consumers)                               ║
║ Rollback:     §6.4 — safety, correctness, reliability, resource triggers  ║
╠══════════════════════════════════════════════════════════════════════════╣
║ DOES NOT PASS CLEAN: items 3 (assumptions), 6 (supply chain),             ║
║ and 10 (external verification) remain open; item 4 unavailable.           ║
╠══════════════════════════════════════════════════════════════════════════╣
║ ARCHITECTURAL GATE QUESTION:                                              ║
║ "Do you approve the recommended architecture (Option 3) and its           ║
║  trade-offs — and do you accept that the nine decision records must be    ║
║  drafted and human-accepted before any implementation begins?"            ║
╚══════════════════════════════════════════════════════════════════════════╝
```

**Route to Stage 2 (`codebase-design`) once approved** — the companion blueprint is `.heisenberg/artifacts/SMART-RIDE-GENESIS-REVIEW/design.md`.
