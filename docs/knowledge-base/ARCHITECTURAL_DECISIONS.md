# Architectural Decisions

Tags and source codes: [README.md](README.md). The records in `docs/adr/` remain the authority. Ten are dated 2026-10-12; FDR-0002 was accepted on 2026-12-03.

## 1. Ratified records

| Record | Decision | Implications | Caveats from this audit |
|---|---|---|---|
| ADR-0001 | Python 3.12 FastAPI modular monolith, monorepo, contract-first; error envelope; correlation ID; Firebase-to-JWT exchange | One language; no blocking CPU in API | Refresh and logout undefined |
| ADR-0002 | PostgreSQL 16 + PostGIS; metric spatial rule; GiST; Redis for cursor and rate limits; persist before fanout | System of record is relational | T-01, T-02, C-08 |
| ADR-0003 | Flutter, Riverpod clean architecture; Android foreground service and battery gate; 15 s heartbeat; dual SOS | Android first | B-05 |
| ADR-0004 | Vite React admin, shadcn, TanStack Query, Zustand, MapLibre; alert states; access audit; March 2027 | No map licence fee | React 18/19 range; D21 says 19 |
| ADR-0005 | APScheduler in own container, spawn pool; 20:00/22:00/22:15/03:00; 120 s; greedy fallback; SEV-2 | No broker | B-07, T-13 |
| DDR-0001 | Row locks; constraints; expand-contract; append-only audit; event and receipt time | | T-11 |
| AIDR-0001 | DEAP, integer chromosome with −1, hard predicates, 1.5 km, minimisation objective, greedy baseline and 65% | | C-01, T-07, T-08 |
| AIDR-0002 | Blended score, linear α, calibrated LR or GB, Brier under 0.15, nightly shadow batch | | C-02, C-03, G-12 |
| AIDR-0003 | 300 m corridor, 60 s and 300 s rules, lazy snapping, persist first | No TFLite | T-01, T-09 |
| FDR-0001 | Ethereal Glass tokens, double bezel, six states, 48 dp | `design-system/tokens.json` needed first | Now web admin only for visual theme |
| FDR-0002 | Mobile: light teal riders, dark driver night mode, Plus Jakarta Sans, no glass; tokens, states and 48 dp carried over | Stitch content not adopted | Night-mode trigger open; co-member sign-off not recorded |

[I] FDR here means *frontend and design* decision record (ADR-INDEX legend). **No functional design requirement documents exist** (B-01).

## 2. Superseded decisions

| Old | New | By |
|---|---|---|
| Node.js or Python | Python FastAPI | ADR-0001 |
| Firebase or MongoDB | PostgreSQL + PostGIS | ADR-0002 |
| Flutter or React Native | Flutter | ADR-0003 |
| Celery, RabbitMQ, Flower | APScheduler worker | ADR-0005 |
| TensorFlow Lite anomaly model | Deterministic corridor | AIDR-0003 |
| Roads snapping on every ping | Lazy batch | AIDR-0003 (D11) |
| Mapbox GL | MapLibre | ADR-0004 (D1) |
| GA at 20:00 only | Two runs around 22:00 lock | ADR-0005 (D10) |
| Hive | `hive_ce` | ADR-0003 (D21) |
| Exponential α, floor 0.15 | Linear, floor 0.2 | AIDR-0002 |
| 3 pings / 45 s | 60 s | AIDR-0003 |
| Dark glass theme on mobile | Hybrid theme | FDR-0002 |
| Masked calling | Chat and scoped tap-to-call | D14 [G] |
| Real wallet | Simulated ledger | D4 [G] |
| "100% positive perception" | Likert 90% and SUS 70 | D19 [G] |

## 3. Decisions that exist only in Genesis (not ratified as records)

Simulated wallet and cash ledger (D4); WebSocket single process (D7); privacy minimisation (D9); silence = confirmed wording (D10, reflected in PROFILE); Firebase test and email fallback (D12); chat and number reveal (D14, A2); test and CI strategy (D20); R2 storage; Nginx, Compose, VPS; GA hyperparameters; no-show model; reassignment ladder; ETA model; JWT lifetimes; rate limits; web cookie auth.

[I] Under Rule 03 several of these (storage, auth session, hosting, payments, maps, push) are technology or pattern choices that should have records before implementation.

## 4. Unresolved architectural matters

| Topic | Finding |
|---|---|
| Booking and assignment lifecycle | B-02 |
| Money model | B-03 |
| Server-side contact alert channel | B-04 |
| GA objective and unassigned riders | C-01, B-07 |
| Redis scope, token revocation | C-08 |
| Outbox and cross-process events | T-06 |
| Telemetry persistence and retention | T-03, G-13 |
| Metric projection | T-01 |
| Driver night-mode trigger | FDR-0002 §4.3 |
| Admin authentication | G-14 |
| Original ADR numbering references | C-14 |

## 5. Changing a decision

Per `core/rules/03-adr-governance.md` and `AGENTS.md`: draft a record as PROPOSED with alternatives, obtain human acceptance, update ADR-INDEX. Nothing in this knowledge base changes a decision.

## 6. History note

Artifacts under `.heisenberg/artifacts/SMART-RIDE-GENESIS-REVIEW/` were written while records were still proposed and recommend a leaner first build (for example deferring Redis). The later accepted records supersede those recommendations. That task's manifest is still `planned` and its receipt lists `verification.md` as owed.
