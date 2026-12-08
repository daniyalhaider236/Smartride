# SmartRide: Master Work Breakdown Structure (WBS) Roadmap

> **HEISENBERG OS v3.0.0 ORBITAL ENGINEERING ROADMAP**  
> **Repository:** SmartRide (`d:\UBERMENSCH`)  
> **Team:** Daniyal Haider (Lead Backend/Data/Algorithms), Umer Khalid (Lead Mobile/AI Integration/Web Admin)  
> **Supervisor:** Dr. Tahir Maqsood (COMSATS University Islamabad, Lahore Campus)  
> **Governing Policy:** `AGENTS.md`  
> **Ceiling Mandate:** WAIVED by the project owner on 2026-12-04. The former limit of 5 files and 300 net lines per leaf task no longer blocks work. The Ceiling column below is kept as a size estimate only. Co-member and supervisor sign-off are not recorded.

---

## Executive Summary & Epic Overview

```mermaid
flowchart LR
    E1["<b>Epic 1</b><br/>Monorepo Scaffolding<br/>& Foundation (Tasks 1.1–1.8)"] --> E2["<b>Epic 2</b><br/>Database Schemas &<br/>Domain Engine (Tasks 2.1–2.8)"]
    E2 --> E3["<b>Epic 3</b><br/>Async APIs & Compute<br/>Worker (Tasks 3.1–3.8)"]
    E3 --> E4["<b>Epic 4</b><br/>The Muses Frontend Studio<br/>(Flutter & Web Admin)"]
    E4 --> E5["<b>Epic 5</b><br/>AI Optimization Engine &<br/>Defense Verification"]
```

---

## Epic 1: Monorepo Scaffolding, Tooling & Foundation
*Objective: Establish contract-first monorepo topology, Dockerized stateful services, and shared contracts without violating the 5-file ceiling.*

| Task ID | Task Title | Owner | Scope / Files Touched | Ceiling | Status |
| :--- | :--- | :--- | :--- | :---: | :---: |
| **Task-1.1** | Repository Foundation & Git Initialization | Daniyal | `.gitignore`, `.env.example`, `README.md`, `git init` on `main`, branch `feat/task-1.1-init` | 3 files | **DONE** |
| **Task-1.2** | Container Topology & Local Dev Environment | Daniyal | `docker-compose.yml` (`postgres:16-postgis`, `redis:7-alpine`), `docker/postgres/init.sql` | 3 files | PENDING |
| **Task-1.3** | Backend & Worker Skeleton Scaffolding | Daniyal | `services/backend/pyproject.toml`, `services/backend/app/main.py`, `services/worker/app/worker.py`, `services/backend/app/core/config.py` | 4 files | **DONE** |
| **Task-1.4** | Shared API Contracts & Envelope Codegen | Daniyal | `packages/contracts/openapi.json`, `packages/contracts/envelope_schema.json`, `scripts/codegen.sh` | 3 files | **DONE** |
| **Task-1.5** | Core Port Interfaces & Architecture Seams | Daniyal | `services/backend/app/adapters/geospatial.py`, `storage.py`, `notifications.py`, `sms.py` | 4 files | PENDING |
| **Task-1.6** | Database Migration Baseline & PostGIS Setup | Daniyal | `services/backend/alembic.ini`, `services/backend/migrations/env.py`, initial migration script | 3 files | **DONE** |
| **Task-1.7** | Continuous Integration Gates & Verification | Umer | `.github/workflows/ci.yml`, `scripts/verify_contracts.py` | 2 files | PENDING |
| **Task-1.8** | Design System Tokens & Muses Boundary | Umer | `design-system/tokens.json` (Ethereal Glass), `design-system/backend-requirements.md` | 2 files | **DONE** |

---

## Epic 2: Data Models, PostGIS Schemas & Core Domain Logic
*Objective: Build ACID-compliant relational and spatial models, pessimistic row locking, and core business aggregates.*

| Task ID | Task Title | Owner | Scope / Files Touched | Ceiling | Status |
| :--- | :--- | :--- | :--- | :---: | :---: |
| **Task-2.1** | Users, Authentication & Verification Schema | Daniyal | `services/backend/app/domain/auth_identity/models.py`, `schemas.py`, migration | 3 files | PENDING |
| **Task-2.2** | Driver Profiles & Vehicle Documentation | Daniyal | `services/backend/app/domain/verification/models.py`, `sensitive_access_log` schema | 3 files | DONE (FR02: guided capture, private upload, console review, audited reveal; S3/R2 adapter needs an account) |
| **Task-2.3** | Recurring Commute Subscriptions & Recurrence | Daniyal | `services/backend/app/domain/subscriptions/models.py`, recurrence generator | 3 files | DONE |
| **Task-2.4** | PostGIS GiST Spatial Indexing & Spatial Seams | Daniyal | PostGIS GiST index migrations, spatial bounding box queries (`ST_DWithin`) | 3 files | DONE (metric GiST indexes: driver route in UTM 43N, commute points on geography; route range query 6 ms over 5,000 routes, NFR-01) |
| **Task-2.5** | Seat Allocation Aggregate & Pessimistic Lock | Daniyal | `services/backend/app/domain/carpool/capacity.py` (`SELECT ... FOR UPDATE`), unit test | 3 files | DONE |
| **Task-2.6** | Fare Calculation & Wallet Ledger | Daniyal | `services/backend/app/domain/billing/ledger.py`, transaction models | 3 files | DONE (FR09: fuel baseline and fair range, turn-based bidding with >30% flag, simulated escrow and weekly cash settlement, console fare audit) |
| **Task-2.7** | Durable Safety & Incident Persistence | Daniyal | `services/backend/app/domain/safety/models.py`, outbox table, persist-before-fanout | 3 files | DONE (`outbox` table, `app/services/outbox.py`, 2026-12-08) |
| **Task-2.8** | Mock Commute Fixtures & Seed Scripts | Umer | `scripts/seed_db.py`, synthetic Lahore commuter and driver fixture data | 2 files | DONE (`scripts/dev/reset-demo.ps1`) |

---

## Epic 3: Async Backend APIs, Real-Time WebSockets & Worker
*Objective: Expose REST endpoints, manage WebSocket telemetry pipelines, and deploy the isolated compute worker.*

| Task ID | Task Title | Owner | Scope / Files Touched | Ceiling | Status |
| :--- | :--- | :--- | :--- | :---: | :---: |
| **Task-3.1** | Auth API & Firebase ID Token Exchange | Daniyal | `services/backend/app/api/v1/auth.py`, JWT service, exchange endpoint | 3 files | DONE |
| **Task-3.2** | Subscriptions & Commuter Schedule API | Daniyal | `services/backend/app/api/v1/subscriptions.py`, router, service | 3 files | DONE |
| **Task-3.3** | Carpool Booking & Seat Reservation API | Daniyal | `services/backend/app/api/v1/rides.py`, booking controllers | 3 files | DONE |
| **Task-3.4** | Real-Time Driver Telemetry WebSocket Gateway | Daniyal | `services/backend/app/api/v1/telemetry_ws.py`, Redis `GEOADD` cursor manager | 3 files | DONE (polling, ADR-0010 proposed) |
| **Task-3.5** | Emergency SOS Dual-Vector API Gateway | Daniyal | `services/backend/app/api/v1/safety_sos.py`, FCM dispatcher | 3 files | DONE (contacts, push + queued SMS fanout, escalation, live link; server SMS waits for a provider) |
| **Task-3.6** | Dedicated Worker Container & APScheduler | Daniyal | `services/worker/Dockerfile`, `services/worker/app/scheduler.py`, `job_runs` logger | 3 files | DONE (minimal) |
| **Task-3.7** | GA Failure Watchdog & Greedy Baseline Fallback | Daniyal | `services/worker/app/jobs/final_run.py`, `services/worker/app/jobs/greedy_matcher.py` | 3 files | DONE (`app/services/optimiser_runner.py`, 2026-12-07) |
| **Task-3.8** | Durable Outbox Relay & Push Notification Worker| Daniyal | `services/worker/app/jobs/outbox_relay.py`, FCM integration adapter | 3 files | DONE (`app/services/relay.py`, `app/adapters/fcm_push.py`; real push verified on phone) |
| **Task-3.9** | Driver Availability API (ADR-0006) | Daniyal | Availability model, router, migration | 3 files | DONE |
| **Task-3.10** | Prototype Proximity Matcher (ADR-0006) | Daniyal | Simple matcher behind the optimiser interface | 3 files | DONE |
| **Task-3.11** | Shared Trip State API (ADR-0006) | Daniyal | Vehicle trip and `leg` model, trip state router, migration | 3 files | DONE |
| **Task-3.12** | Per-day Commute & Driver Schedules (documentation FR03-01, added 2026-12-09) | Daniyal | `commute_day_times` and `availability_day_windows` tables, schedule in commute and availability APIs, per-day ride generation and matching windows, weekly editors in the app | 3 files | DONE (each weekday its own times or off, for riders and drivers; same-times-every-day still works; phone check pending) |

---

## Epic 4: The Extended Muses Frontend Studio (Mobile & Web Admin)
*Objective: Build the Flutter mobile application (Rider/Driver) and React Web Admin portal adhering to Ethereal Glass tokens.*

| Task ID | Task Title | Owner | Scope / Files Touched | Ceiling | Status |
| :--- | :--- | :--- | :--- | :---: | :---: |
| **Task-4.1** | Flutter Scaffold & Riverpod Architecture Core | Umer | `apps/mobile/pubspec.yaml`, `apps/mobile/lib/main.dart`, `apps/mobile/lib/core/` | 4 files | **DONE** |
| **Task-4.2** | Mobile Design Tokens & Ethereal Glass Theme | Umer | `apps/mobile/lib/theme/tokens.dart`, `app_theme.dart` (zero raw hex/px) | 3 files | DONE |
| **Task-4.3** | Authentication & Phone OTP Verification Flow | Umer | `apps/mobile/lib/features/auth/` (presentation, state, repository) | 4 files | DONE |
| **Task-4.4** | Commuter Recurring Ride Subscription View | Umer | `apps/mobile/lib/features/subscriptions/` (screens, map picker) | 4 files | DONE |
| **Task-4.5** | Background GPS Service & OEM Battery Bypass | Umer | `apps/mobile/lib/features/tracking/background_service.dart`, battery settings screen | 3 files | DONE (`lib/features/tracking/`: app-wide tracker, location foreground service with wake lock, battery-exemption and maker autostart screen; tracking ends if the app is swiped away; phone check of screen-off sharing pending) |
| **Task-4.6** | Live Vehicle Tracking & 60fps Route Display | Umer | `apps/mobile/lib/features/tracking/live_map_view.dart`, polyline renderer | 3 files | DONE |
| **Task-4.7** | Zero-Delay SOS Screen & Dual-Vector Trigger | Umer | `apps/mobile/lib/features/safety/sos_widget.dart`, native SMS intent | 3 files | DONE (3 s hold, SMS intent with live link, dial 15/1122, 30 s I-am-safe; Task-3.5) |
| **Task-4.8** | Web Admin Portal (Vite + React + MapLibre GL) | Umer | `apps/web-admin/` (scaffold, MapLibre fleet map, anomaly alert queue) | 5 files | DONE (staff cookie login, alert queue, audited phone reveal, live map; 2026-12-08) |
| **Task-4.9** | Mobile Network & Session Core | Umer | `apps/mobile/lib/core/network/`, token storage | 4 files | DONE |
| **Task-4.10** | Role Selection & App Shell | Umer | Role screen, rider and driver navigation | 4 files | DONE |
| **Task-4.11** | Driver Availability Screen | Umer | `apps/mobile/lib/features/availability/` | 4 files | DONE |
| **Task-4.12** | Daily Confirm or Skip Screen | Umer | `apps/mobile/lib/features/rides/` confirmation | 3 files | DONE |
| **Task-4.13** | Match Result Screens | Umer | Rider and driver match views | 4 files | DONE |
| **Task-4.14** | Trip Completion Flow | Umer | Arrive, on board, complete, summary | 4 files | DONE |

---

## Epic 5: AI Engine, Calibration & Academic Defense Verification
*Objective: Implement DEAP Genetic Algorithm, Calibrated Driver Risk classifier, Anomaly Corridor, and defense evidence artifacts.*

| Task ID | Task Title | Owner | Scope / Files Touched | Ceiling | Status |
| :--- | :--- | :--- | :--- | :---: | :---: |
| **Task-5.1** | DEAP Genetic Algorithm Multi-Objective Core | Daniyal | `services/worker/app/optimizer/deap_engine.py`, fitness functions | 3 files | DONE (`app/domain/matching/ga.py`, 2026-12-07) |
| **Task-5.2** | Empirical Baseline Comparator & Overlap Metrics | Daniyal | `services/worker/app/optimizer/benchmark.py` (>65% overlap vs greedy baseline) | 3 files | DONE (`app/domain/matching/benchmark.py`, `docs/evaluation/ga-benchmark/`; GA at 98-100% of proven optimum; +65% target shown unreachable, see summary) |
| **Task-5.3** | Hybrid Driver Scoring & Platt/Brier Calibration | Umer | `services/worker/app/ml/driver_risk_model.py`, calibration curves | 3 files | DONE (hybrid score, LR + Platt, nightly 22:40; Brier 0.154 on synthetic data, target 0.15 not met, see report) |
| **Task-5.4** | Deterministic 300m Spatial Corridor Anomaly Engine | Daniyal | `services/backend/app/domain/safety/corridor_engine.py`, Shapely buffer | 3 files | DONE (`app/domain/safety/corridor.py`, 98.9% simulated accuracy; straight-line route limit, see verification) |
| **Task-5.5** | Lazy Google Roads API Snapping & Batch Enrichment| Umer | `services/worker/app/jobs/roads_snapping.py`, async batch client | 3 files | PENDING |
| **Task-5.6** | End-to-End System Smoke Verification & Golden Path| Both | Integration test script covering golden commute path (onboard -> match -> track -> complete) | 3 files | DONE (two clean rehearsal runs, 2026-12-05) |
| **Task-5.7** | Rider No-Show Prediction & Mitigation (documentation FR07, added 2026-12-08) | Daniyal | `app/ml/noshow_model.py`, nightly risk scoring, 60-min reminder, 15-min standby pre-alert | 3 files | DONE (LR + Platt, Brier 0.121 on synthetic data; rain has no live source yet) |
| **Task-5.8** | Automated Driver Reassignment (documentation FR08, added 2026-12-08) | Daniyal | `app/services/reassignment.py`, 45/30/20-min escalation, top-3 backups from the hybrid score, surge broadcast | 3 files | DONE (TC-08 steps 1-4 automated; phone check pending) |
| **Task-5.9** | Two-way Ratings & Punctuality (documentation FR14-01, UC14, TC-14, added 2026-12-09) | Daniyal | `ratings` table, `app/services/ratings.py`, nightly driver rating/punctuality and rider punctuality, matching priority | 3 files | DONE (TC-14 steps 1-4 automated; rating feeds nightly driver score, rider punctuality lowers matching priority; reckless-driver suspension and Green Commute badge await product decisions; phone check pending) |

---

## Active Task Anchor
- **Active Leaf Task:** `Task-1.1: Repository Foundation & Git Initialization`
- **Assigned Developer:** Daniyal Haider
- **Target Branch:** `feat/task-1.1-init`
