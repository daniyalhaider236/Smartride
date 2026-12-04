# Project Overview

Tags and source codes: [README.md](README.md).

## 1. What SmartRide is

A subscription-based platform for **recurring commutes**: a rider states pickup, destination, weekdays and times once, and the system confirms, assigns, groups and monitors each day's ride (PROP abstract; FINAL 1.1, 1.3) [D].

Final year project, BS Software Engineering, COMSATS University Islamabad, Lahore Campus. Team: Daniyal Haider and Umer Khalid. Supervisor: Dr. Tahir Maqsood [P].

**Status:** planning and documentation only. No product source, tests or git repository (ROADMAP; CLAUDE.md).

## 2. Problem

PROP "Problem Statement" and FINAL 1.2 [D]:

| Problem | SmartRide response |
|---|---|
| Daily re-booking of identical trips | Weekly or monthly recurring subscription |
| Fixed routes are not safety-monitored | Route corridor and stop detection, SOS |
| Only reactive handling of no-shows | Risk prediction, reminders, standby and reassignment |
| Carpooling ignores hard constraints | Constrained genetic-algorithm grouping |
| Drivers have unpredictable demand | Declared corridors and windows, recurring riders |
| Arrival time uncertainty | Probabilistic departure buffer |

[I] The core value is predictability. Almost every feature exists to make tomorrow's commute certain the night before and safe while it happens.

## 3. Users and stakeholders

(FINAL 2.2; Genesis Q3.1, Q3.2, Q1.7)

| Actor | Interest | Notes |
|---|---|---|
| Rider / commuter | Low effort, punctuality, fair cost, safety | University students first; corporate commuters also targeted [G] |
| Driver / captain | Recurring income, minimal detour, verified co-riders | Peer commuters and professional captains [G] |
| Dispatcher, safety officer, super admin | Document review, alert triage, audit | Web portal roles [G] |
| University transport administration | Accreditation, congestion, reporting | |
| Parent / guardian | Live location through a share link, no app | |
| Emergency contacts | Receive SOS alerts | Delivery path unresolved (B-04) |
| Nightly worker | System actor | |
| Supervisor and examiners | Falsifiable evidence | |

Pilot geography: Wapda Town, Johar Town, DHA, Gulberg to COMSATS Lahore (Genesis Q4.8; FINAL 1.5.1).

## 4. Feature map

| Feature | Basis | Standing |
|---|---|---|
| Phone OTP sign-in, JWT, rider/driver switch | ADR-0001, ADR-0003 | [A] |
| Driver document onboarding and review | ADR-0004 context, Genesis Q1.9, Q2.14 | [A] intent, [G] detail |
| Recurring subscriptions, smart-corner pickup | PROP; Genesis Q3.3, Q3.11 | [D][G] |
| Daily confirm or skip | ADR-0005 (22:00 lock); Genesis Q3.4 | [A] schedule, [G] semantics |
| Nightly carpool optimisation with fallback | ADR-0005, AIDR-0001 | [A] |
| Hybrid driver scoring | AIDR-0002 | [A] |
| No-show prediction and mitigation | PROP; Genesis Q4.9, Q4.10 | [D][G] |
| Driver reassignment | PROP; Genesis Q3.9, Q4.11 | [D][G] |
| Fare negotiation, market-fair baseline | PROP; Genesis Q2.9, Q3.5 | [D][G] |
| Simulated wallet and weekly cash ledger | Genesis Q3.6 (D4) | [G] |
| Live tracking | ADR-0002, ADR-0003 | [A] |
| Probabilistic ETA | PROP; Genesis Q4.12 | [D][G] |
| Route deviation and stop detection | AIDR-0003 | [A] |
| SOS dual vector | ADR-0003 §2.3 | [A] |
| Women-only commute | PROP; AIDR-0001 §2.2 (hard filter) | [A] filter, [OPEN] verification |
| Chat, canned replies, scoped tap-to-call | Genesis Q3.16 (D14, A2) | [G], no FR |
| Guardian live share link | Genesis Q3.17 | [G] |
| Ratings and 5-minute grace | Genesis Q3.12, Q3.13 | [G] |
| Exam mode | Genesis Q3.18 | [G] |
| Ride preferences, CO2 badges, punctuality discount | Genesis Q3.10, Q3.19 | [G], no FR |
| Dispatcher web portal | ADR-0004, phased March 2027 | [A] |

## 5. Scope boundaries

Excluded (PROP scope; FINAL 1.1) [D]: in-app real-time traffic navigation, advanced ML fare prediction, full commercial ride-hailing infrastructure, commercial payment processing. Excluded or deferred [G]: live banking integration (D4), masked calling (D14), TFLite anomaly models (superseded by AIDR-0003 [A]), Gantt view in the portal (D22), multi-worker socket scaling (D7).

## 6. Success criteria

| Measure | Target | Source |
|---|---|---|
| Driver risk classifiers | Brier below 0.15 with reliability diagrams | AIDR-0002 [A] |
| GA versus greedy baseline | At least 65% route-overlap efficiency improvement and lower mean detour | AIDR-0001 [A]; see T-08 |
| Anomaly detection | At least 95% accuracy in simulation | PROP; AIDR-0003 consequences |
| Probabilistic ETA | At least 20% lower late-arrival rate | PROP [D] |
| Booking effort | At least 80% reduction | Genesis Q3.20 |
| Late arrivals | Below 5% | Genesis Q3.20 |
| Safety perception | At least 90% "felt safer" among female beta users | D19 |
| Usability | SUS at least 70 | D19 |
| Acceptance | All functional benchmarks plus live supervisor demo | PROP |

## 7. Constraints

- Two-person team; modular monolith, no broker (ADR-0001, ADR-0005) [A].
- Android first, iOS best effort; minimum Android 8.0, iOS 14.0 (ADR-0003 [A]; Genesis Q2.17).
- Low or zero cost (FINAL 1.5.2) [D]; see C-19.
- Each leaf task at most 5 files and 300 net lines; branch and reviewed pull request (ROADMAP; `config/workflow.json`).
- Tests run only on request [P]; CI strategy in D20 [G].
- Proposal similarity limit under 20% (certificate) [D].

## 8. Timeline

| Source | Plan |
|---|---|
| PROP team table | August 2026 to May 2027 |
| ADR-0004 | Web admin March 2027 |
| FYP1 §8 | 30% prototype due 14 December (see B-10) |
| ROADMAP | 5 epics, 38 leaf tasks; Task-1.1 READY |
