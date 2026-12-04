# SmartRide Project Understanding Report

Date: 2026-12-03. **Fact** means documented in a repository source. **Assessment** means this audit's interpretation. Finding IDs refer to [OPEN_QUESTIONS_AND_RISKS.md](OPEN_QUESTIONS_AND_RISKS.md); inspection coverage is in [README.md](README.md).

## 1. The product

**Fact.** SmartRide is a recurring-commute scheduling and carpooling platform for students and office commuters in Lahore. A commute is declared once; the system confirms it each evening, groups riders with drivers overnight, tracks the trip and handles safety incidents. It is a two-person final year project at CUI Lahore. No product code exists.

**Assessment.** The product's promise is "tomorrow's ride is settled tonight and watched while it happens". Subscription, confirmation lock, optimisation, no-show handling and reassignment serve the first half; tracking, anomaly rules, SOS, women-only filtering and verification serve the second.

## 2. Architecture

**Fact.**

| Component | Responsibility |
|---|---|
| Flutter app (Riverpod, Android first) | Rider and driver UI, background GPS, SOS, offline queue |
| FastAPI modular monolith | Auth, transactions, WebSockets, live anomaly rules, safety persistence |
| Worker container (APScheduler) | 20:00 and 22:15 matching, fallback, batch scoring, backups |
| PostgreSQL 16 + PostGIS | System of record and spatial queries |
| Redis | Live GPS cursor and rate limits |
| React + MapLibre admin | Verification and incident triage, from March 2027 |
| Firebase, FCM, Google Maps and Roads, R2 | Identity, push, maps, post-trip snapping, document storage |

**Assessment.** The split is sound for two developers: one deployable backend, one compute process, one authoritative database. There is no separate AI service, and route anomaly detection is not ML. The weak points are the hand-off between worker and API (T-06), where live telemetry is kept (T-03) and the unwritten API contract (G-01).

## 3. Features and workflows

| Feature | Workflow (documented) | Confidence |
|---|---|---|
| Sign-in | Phone OTP → Firebase token → SmartRide JWT | High |
| Driver verification | Capture → private upload → dispatcher review → audited decision | Medium |
| Subscription | Map pickup and dropoff → smart corner → days and times → women-only or exam mode | Medium |
| Daily loop | 20:00 prompt → 22:00 lock (silence confirms) → 22:15 optimise → notify by 22:30 | High on timing |
| Carpool | Hard filters → GA → commit; greedy on failure | Medium |
| No-show | P ≥ 0.65 → reminder T−60 → standby after 15 min | Medium |
| Reassignment | T−45 alert → T−30 top-3 backups → T−20 broadcast | Low: key terms undefined |
| Fare | Fair baseline → offer and counter → record in simulated ledger | **Low** |
| Tracking | Adaptive GPS → Redis cursor → socket → map, ETA, share link | Medium |
| Anomaly | 300 m / 60 s or under 3 km/h / 300 s → persist → alert | High on rules |
| SOS | Hold 3 s → persist and broadcast; SMS composer; police dial | Medium; delivery gaps |
| Chat and call | In-app chat; number reveal scoped; never on women-only rides | Low: no requirement |
| Ratings | Two-way stars and tags → scores; 5-minute grace | Medium |
| Dispatch | Four-state alert queue, audited reveals | Medium |

**Assessment.** How booking, carpool assignment, bargaining and seat reservation fit into one flow is not documented (B-02). I cannot describe the end-to-end ride lifecycle without inventing it.

## 4. Mobile frontend

**Fact.** One binary, two roles. The Stitch folder holds 35 HTML screens: entry and auth (splash, welcome, login, sign-up, role), rider (home, search, map picker, preferences, recurring schedule, driver list and details, matching, confirmation, my rides, tracking, QR pass, notifications, account, profile, safety, help) and driver (home, availability, requests, request detail, bookings, active trip, schedule, earnings, notifications, profile). Only about a dozen have a usable preview image; 19 previews are black, 3 nearly blank and 1 absent. There are no links between screens.

**Fact.** About twenty required surfaces have no design, including OTP entry, document capture, battery-permission gate, women-only toggle, daily skip, fare bargaining, wallet, anomaly prompt, emergency contacts, chat and rating.

**Assessment.** The designs look like a generic US campus product. They conflict with ratified decisions on theme, font, login, currency, payments and navigation, and add undocumented features (QR boarding, audio PIN, silent duress, vehicle tiers, payroll subsidy) (B-09). **Update:** the visual theme was settled the same day by FDR-0002; the content conflicts remain. Screen inventory and per-screen states are in [MOBILE_APP_SPECIFICATION.md](MOBILE_APP_SPECIFICATION.md). Forms, validation and endpoints are only partly specified.

## 5. Backend, data, API, integrations

**Fact.** Concurrency, audit and migration rules are ratified. About fifteen entities are named. Error and success envelopes are fixed. Only one endpoint is ratified.

**Assessment.** The data model is a sketch, not a schema: no vehicle-trip entity, ride instances without `leg` in the ERD, ratings without a ratee, no emergency contacts, availability, chat, share tokens or verification cases (G-02). I have listed a possible API surface and marked it as proposal only.

## 6. AI and optimization

**Fact.** DEAP GA with greedy baseline and fallback; driver score blending heuristic and calibrated classifier with α = max(0.2, 1 − trips/30); no-show classifier and μ + 1.65σ ETA from Genesis only; deterministic anomaly engine.

**Your remembered details, checked.** 22:00 collection deadline: confirmed. 22:15 optimization start: confirmed. Python and DEAP: confirmed. Greedy fallback: confirmed, triggered by crash, memory failure or 120 s. One addition: a 20:00 provisional run. One correction: there is no ML component for route anomalies.

**Assessment.** The objective function is in conflict (C-01), the chromosome does not encode pickup order (T-07), and the 65% criterion may not be achievable as worded (T-08). All model evidence will be synthetic until a beta exists.

## 7. Security, safety, payments

**SOS, fact.** Server path persists first and needs no further action; device path is an SMS composer with a tracking link; no ML dependency.

**SOS, assessment.** Contacts without the app may not be reached (B-04); the SMS path needs a tap, so the offline guarantee is overstated (B-05); the final documentation attaches the anomaly countdown to SOS (B-06).

**Privacy, fact.** Sensitive-access log, private document storage, scoped number reveal, women-only filtering at database level. **Assessment.** Riders are never verified (B-08) and there is no retention policy (S-02).

**Payments, your remembered rules, checked.** Simulated wallet and weekly cash ledger: documented in Genesis. A 22:00 next-morning fare deadline: **not found**. Driver balance release after campus geofence verification: **not found**. Fare locking, cancellation and refund policy: **not found**. Subscriptions exist, but no price or billing rule. I will not treat any of the missing items as requirements without your approval (B-03).

## 8. Key business rules

Silence at 22:00 confirms. Gender and capacity are hard filters. Pickup within 1.5 km of the driver route. Smart corner within 200 m. Five-minute grace. No-show threshold 0.65. Reassignment at 45/30/20 minutes. Bids over 30% from baseline flagged. Women-only rides never reveal numbers. Safety events persist before broadcast. Seats change only under row lock. Full list: [BUSINESS_RULES.md](BUSINESS_RULES.md).

## 9. Contradictions and outdated documentation

Most important:

1. GA objective: final documentation uses the Genesis formula over the ratified one, and the reconciliation notes wrongly call them equivalent (C-01).
2. Reconciliation notes wrongly say gradient boosting is not ratified (C-02).
3. Heuristic score inputs differ from AIDR-0002 (C-03).
4. "Skip up to 12 hours before pickup" clashes with the 22:00 lock (C-04).
5. "No rider unassigned" clashes with the unassigned allele (B-07; already recorded by the team).
6. Stitch designs versus FDR-0001 and ADR-0001 (B-09; visual theme since resolved by FDR-0002).
7. Two different "Updated" proposals; the `docs/` one has regressions (C-12).
8. FYP1 claims full iOS parity (C-10).
9. Requirement-to-test mapping is mechanical and partly wrong; roadmap is 38 tasks, not 36 (C-15, C-13).

Outdated: the original proposal's technology options and TFLite; Celery references in Genesis drafts; the prior review artifacts' "all proposed" status.

## 10. Missing specifications

No approved functional specification (B-01), API contract (G-01), complete schema (G-02), state machines (G-03), payment rules (B-03), emergency-contact and incident procedures (G-04, G-05), share link (G-06), chat (G-07), fare formula (G-09), model labels (G-10 to G-12), privacy lifecycle (G-13), admin login (G-14), reassignment details (G-15).

## 11. Main technical and implementation risks

| Rank | Risk |
|---|---|
| 1 | Prototype date of 14 December with nothing built (B-10) |
| 2 | Scope against two developers (R-01) |
| 3 | Undefined ride lifecycle and money rules force rework (B-02, B-03) |
| 4 | SOS delivery gaps (B-04, B-05) |
| 5 | Spatial and cache errors in ratified text: Web Mercator corridor about 256 m instead of 300 m; Redis geo members cannot expire individually (T-01, T-02) |
| 6 | Telemetry durability undefined (T-03) |
| 7 | Success criteria at risk (T-08, T-09, T-10) |
| 8 | Roadmap lacks tasks for several requirements (G-08) |

## 12. Readiness assessment

| Area | Ready? | Condition |
|---|---|---|
| Repository setup, containers, skeletons (Tasks 1.1–1.3) | **Yes** | Task manifest per governance |
| Envelopes, adapters, migration baseline (1.4–1.6) | **Yes, mostly** | Settle request ID format |
| Authentication backend and app flow | **Mostly** | Confirm login method; no OTP design |
| Design tokens | **Yes** | FDR-0002 |
| Mobile screens | **Partly** | Missing designs; login and Stitch content |
| Subscriptions | **Partly** | C-04, schema additions |
| Seat locking | **Partly** | T-11, booking lifecycle |
| Telemetry and tracking | **Partly** | T-02, T-03, message schema |
| Anomaly engine core math | **Mostly** | T-01 amendment |
| SOS persistence | **Partly** | B-06 confirmation, contacts model |
| SOS contact delivery | **No** | B-04 |
| GA and baseline | **Partly** | C-01, T-07, T-08 |
| Scoring, no-show, ETA | **No** | Labels and records |
| Bargaining, payments, reassignment, chat | **No** | B-02, B-03, G-07, G-15 |
| Web admin | **Not yet due** | G-14 |

**Verdict.** Ready to start foundation work. **Not ready** to build the product end to end. I understand the stated architecture and rules well enough to build the skeleton without guessing. I do not have enough to build the ride lifecycle, money flow, UI or emergency delivery without making decisions that belong to you.

**Limits of this understanding.** It rests on documents only. The original proposal `.docx` is missing; most Stitch previews are black and the HTML was not run; some diagrams, embedded images and parts of earlier artifacts were not reviewed. Nothing was tested because nothing exists to test. Third-party limits (FCM, Firebase billing, Redis, Android SMS behaviour) are stated from general engineering knowledge and were not re-verified online.

## Decisions needed first

1. Date and scope of the December prototype (B-10).
2. Functional authority and ride lifecycle (B-01, B-02).
3. Money rules (B-03).
4. Login method and driver night-mode trigger (C-09, B-09).
5. SOS delivery and rider verification (B-04, B-08).
