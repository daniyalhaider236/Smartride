# SmartRide Final Documentation — Reconciliation Notes

**Deliverable companion to:** `SmartRide_Final_Documentation.docx`
**Prepared:** 2026-11-12
**Purpose:** The proposal predates the ratified technology and architecture decisions. The decision
records in `docs/adr/` (ADR-0001…0005, DDR-0001, AIDR-0001…0003, FDR-0001 — all ACCEPTED 2026-10-12)
and the consolidated Master Genesis Specification are the technical source of truth. Where the
proposal and the ADRs/FDRs conflict, **the ADRs/FDRs win**. Every conflict found is listed below;
none was silently resolved.

**Precedence order used throughout the report:**
Ratified ADR / DDR / AIDR / FDR  >  `config/project-profile.json`  >  Master Genesis Specification
(consolidated, pre-ratification)  >  Genesis domain drafts (`docs/genesis/`)  >  Updated proposal
(`SmartRide Proposal Final Version - Updated.docx`)  >  Original proposal (`SmartRide (Final Version).docx`).

**Important context:** the updated proposal was itself revised on 2026-10-25 against the ADRs
(29 controlled replacements, audit in `docs/SmartRide Proposal Final Version - Change Report.md`,
change IDs C01–C26). Most technology conflicts therefore exist between the **original** proposal and
the ADRs, and were already corrected in the updated proposal. Section A records the original-proposal
conflicts (now historical), Section B records conflicts that **still** exist in the updated proposal,
Section C records conflicts internal to the decision records, Section D records proposal defects that
were flagged but not silently fixed, and Section E records items documented nowhere.

---

## A. Original proposal vs ADR/FDR (resolved by the 2026-10-25 proposal revision; report follows ADRs)

| # | Original proposal said | ADR/FDR says | Report uses |
|---|---|---|---|
| A1 | Backend "A Python or Node.js server" | ADR-0001: Python 3.12 + FastAPI (Uvicorn/`uvloop`) modular monolith; Node.js eliminated because DEAP/Shapely/scikit-learn are Python-native | Python 3.12 + FastAPI modular monolith |
| A2 | Database "a real time database (e.g. Firebase or MongoDB)" | ADR-0002 + DDR-0001: PostgreSQL 16 + PostGIS 3.4 as system of record; Redis 7.x ephemeral only | PostgreSQL 16 + PostGIS + scoped Redis |
| A3 | Mobile "Flutter or React Native" | ADR-0003: Flutter 3.24+ (Dart 3.5+) with Riverpod 2.x Clean Architecture; React Native eliminated | Flutter 3.24+ only |
| A4 | "TensorFlow Lite for Anomaly models" | AIDR-0003 (supersedes TFLite): deterministic 300 m Shapely/PostGIS corridor math; no on-device ML | Shapely corridor engine |
| A5 | Background scheduling unspecified; first Genesis draft proposed Celery + RabbitMQ + Flower | ADR-0005 (supersedes Celery): APScheduler 3.x in dedicated worker container + ProcessPoolExecutor + greedy fallback | APScheduler worker |
| A6 | Microservice wording in team activities | ADR-0001: modular monolith | Modular monolith |

## B. Conflicts still present in the UPDATED proposal (ADR/FDR wins)

| # | Updated proposal says | ADR/FDR says | Report uses |
|---|---|---|---|
| B1 | §9.2 "Google Maps Platform API: used for initial route distance calculations, route compatibility analysis for carpooling, and polyline generation"; §System Architecture "Google Maps API is used to check compatibility with route, as well as calculate distance" | ADR-0002/AIDR-0001: route overlap, detour and candidate filtering are computed with PostGIS (`ST_DWithin`, `ST_Buffer`, `ST_LineLocatePoint`) and Shapely; ADR-0003/0004: Google Maps SDK renders maps on mobile only, web admin uses MapLibre/OSM; AIDR-0003: Google Roads API only for lazy post-trip snapping | PostGIS/Shapely for all matching geometry; Google Maps SDK = mobile rendering; Roads API = deferred enrichment only |
| B2 | §9.1 "Scikit-Learn for ETA and calibrated Logistic Regression / Gradient Boosting for Hybrid Scoring and Cancellation Risk models" | AIDR-0002: calibrated Logistic Regression is the production scorer, Random Forest is the offline challenger; Gradient Boosting is not part of the ratified record | Logistic Regression (Platt/isotonic calibrated) + Random Forest challenger; Gradient Boosting noted as proposal-only |
| B3 | §9.2 lists no object-storage service for driver documents | Genesis Q5.13 and ADR lineage: Cloudflare R2 private buckets, pre-signed 15-minute URLs, zero egress fees | Cloudflare R2 (marked as Genesis-sourced, not proposal-sourced) |
| B4 | §9.1 "Flutter … consistent user experience on both Android and iOS" (parity implied) | ADR-0003: single codebase but Android is the live-trial target (foreground service, OEM battery exemption); iOS background location is best-effort and needs separate Apple provisioning | Android-first, iOS best-effort |
| B5 | Proposal contains no web-admin technology in §9 tools list beyond the team-activity line | ADR-0004: Vite + React 18/19 + TypeScript + Tailwind/shadcn + MapLibre GL JS, phased March 2027 | ADR-0004 stack and phasing |
| B6 | Proposal is silent on payments | Genesis Q3.6 (Revision D4): simulated in-app wallet + weekly cash-settlement ledger; no live banking/KYC | Simulated wallet + cash ledger |
| B7 | Proposal operational logic implies matching "once a rider has booked" | ADR-0005 + Genesis D10: two-phase nightly batch (20:00 provisional, 22:00 lock, 22:15 binding, notices before 22:30) | Nightly two-phase batch |

## C. Conflicts internal to the decision records (ratified ADR/AIDR wins over pre-ratification Genesis)

| # | Conflict | Resolution used in report |
|---|---|---|
| C1 | **Hybrid scoring decay.** AIDR-0002 (ratified): per-driver α = max(0.2, 1 − N_trips/30) — 100% heuristic at 0 trips, 80% ML-weighted at 30 trips. Master Genesis Q4.5 (pre-ratification): inverse exponential α(N) = 0.15 + 0.85·e^(−0.005N), 15% floor near N≈500 | **AIDR-0002** linear per-driver decay with 0.2 floor; Genesis exponential form recorded as superseded draft |
| C2 | **Route-deviation trigger.** AIDR-0003 (ratified): outside 300 m corridor continuously ≥ 60 s (20 consecutive 3 s pings). Genesis Q4.13: ≥ 3 consecutive pings (> 45 s) | **AIDR-0003** (60 s / 20 pings) |
| C3 | **GA fitness sign convention.** AIDR-0001: min F = w₁·DetourTime − w₂·CostSavings − w₃·SafetyRating. Genesis Q4.2: max F = w₁·Overlap − w₂·Detour − w₃·EmptySeats − Penalties with w = (1.0, 0.5, 0.2), infeasible penalty 10,000; Q4.4 hyperparameters P=100, G=50, Pc=0.8, Pm=0.15, tournament k=3 | Report presents the Genesis maximization form with hyperparameters (the more complete statement) and notes it is the sign-equivalent of the AIDR-0001 minimization |
| C4 | **Design-token palette.** FDR-0001 (ratified): deep slate canvas `#0b0f19`, accents emerald `#10b981`, amber `#f59e0b`, crimson `#ef4444`; Plus Jakarta Sans / Geist. Genesis Q6.1–Q6.3: OLED `#050505`, Electric Emerald `#00E599` | FDR-0001 token governance (single `tokens.json`, zero-arbitrary rule, Vermeer 6 states, 48×48 dp) with both palettes recorded as token-set revisions |
| C5 | **Genesis traceability matrix ADR numbering** ("ADR-0002 (Flutter)", "ADR-0003 (PostGIS)", FDR-0002/0003/0004) does not match the ratified ADR-INDEX (ADR-0002 = database, ADR-0003 = mobile, single FDR-0001) | Report uses ratified **ADR-INDEX** numbering exclusively |
| C6 | **GPS cadence.** ADR-0002/Genesis Q2.5: 3 s moving, 10 s stationary or >15° heading change; Genesis Q5.5 once mentions "1-second GPS pings" | 3 s adaptive cadence (ADR-consistent); the 1 s mention treated as a draft error |

## D. Proposal defects flagged, NOT silently fixed

| # | Defect | Handling in report |
|---|---|---|
| D1 | Related Work in-text citations [1]–[4] name Uber/Careem/inDrive/Bykea, but the reference list holds unrelated papers ([1] Kanwal opinion mining, [2] Hui IoT sensing, [3] Wang courier displacement, [4] Tuncel ride-matching); [5]/[6] are cited as "Ma et al." and "Santi et al." but the list holds Masoud & Jayakrishnan and Alonso-Mora et al. The 2026-10-25 revision explicitly *retained* these citations unchanged | Chapter 2 cites a **corrected** IEEE list (Chapter 6): [1] Uber, [2] Careem, [3] inDrive, [4] Bykea official sources; [5] Masoud & Jayakrishnan; [6] Alonso-Mora et al.; [7] Santi et al.; plus academic sources for GA/VRP, calibration and spatial engines. The proposal's original mismatched pairing is preserved here for the record |
| D2 | Proposal heading typos: "Success Criterion", "Team Roles and Responsibilites"; internal numbering "6.1/6.2" under an unnumbered heading | Corrected spellings and clean numbering used in report headings; original retained in proposal |
| D3 | Proposal team-role titles ("Group Leader & Backend Architect", "Lead Developer & AI Specialist") differ from `config/project-profile.json` roles and from joint ADR authorship | §5.2 keeps the proposal's per-person activity allocation; profile/ADR roles cited alongside |
| D4 | Plagiarism certificate states similarity index 15% for the *proposal*; no report exists for this final document | Appendix B placeholders; marked `[TBD - source needed]` |

## E. Items documented nowhere — marked `[TBD - source needed]` in the report

| # | Item | Where it appears |
|---|---|---|
| E1 | Executed hosting provider contract (Genesis Q5.20 recommends Ubuntu 22.04 VPS, 4 vCPU / 8 GB on DigitalOcean/Hetzner; no procurement record exists) | §5.3, §5.4 |
| E2 | Complete canned rejection-reason catalogue beyond the three examples in Genesis Q1.9 ("CNIC expired", "Vehicle model mismatch", "Blurry license scan") | §2.3.1 FR02 |
| E3 | Turnitin plagiarism / AI-similarity reports for the final document | Appendix B |
| E4 | Live beta-test telemetry needed to train the production classifiers (only synthetic generators specified, Genesis Q4.8 / AIDR-0002) | §4.2, §5.6 |

## F. Implementation-status evidence (drives every "Planned" / "Pending" marking)

- `roadmap_wbs.md`: 36 leaf tasks across 5 epics; **Task-1.1 READY**, Tasks 1.2–5.6 **PENDING**.
- `.heisenberg/artifacts/SMART-RIDE-GENESIS-REVIEW/design.md` §1.1: "Zero product source files.
  Zero runtime. Zero tests." Verified symbol inventory = 0.
- Therefore in the report: every Functional Requirement is **Planned**; every test case is
  **Pending** with *Executed by*, *Execution Date* and *Actual Result* left blank; §5.5 screenshots
  are captioned placeholders; no requirement is marked Implemented and no test is marked Pass.

## NFR-02 GA target reworded (2026-12-07, owner-approved)

Old: "the GA shall beat the greedy baseline by at least 65 percent route-overlap efficiency with lower mean detour"
(also in §1 objectives summary, §3.8.7 AIDR-0001, TC-06 step 4, §4.2.3).
New: "the GA shall reach at least 95 percent of the proven optimal route overlap (exact min-cost-flow bound) and
exceed the greedy insertion baseline, with every pickup within the 1.5 km detour limit".
Why: Task-5.2 benchmark (`docs/evaluation/ga-benchmark/summary.md`) computed the exact optimum per roster; no matcher
can beat greedy by more than +9% to +33% there, so 65% was unreachable. Measured: GA at 98.2-100% of optimum,
greedy at 75-92%. AIDR-0001 §2.3 carries the same amendment.
