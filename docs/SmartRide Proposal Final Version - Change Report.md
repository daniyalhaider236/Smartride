# SmartRide Proposal — Sourced Change Report

**Task:** SMART-RIDE-PROPOSAL-UPDATE  
**Date:** 2026-10-25  
**Original preserved:** `SmartRide (Final Version).docx`  
**Deliverable:** `SmartRide Proposal Final Version - Updated.docx`

## Scope

The revision applied 29 exact text replacements across 26 approved locations. Changes were limited to statements conflicting with, or materially incomplete against, ACCEPTED ADRs/AIDRs and the current project profile. Accurate existing wording, student details, certificates, references, images, tables, and formatting were retained.

| Change IDs | Proposal area | Controlled update | Authoritative source |
|---|---|---|---|
| C01, C04, C12 | Abstract, objectives, carpooling logic | Replaced route-sharing/overlap-only GA wording with cumulative-detour minimization while accounting for cost savings and driver safety ratings. | AIDR-0001 §2.2 |
| C02, C10 | Introduction, driver scoring | Replaced Random Forest with calibrated Logistic Regression or Gradient Boosting. | AIDR-0002 §2.2 |
| C03, C09, C11 | Objectives, scoring algorithm | Retained hybrid scoring throughout; specified `alpha = max(0.2, 1.0 - N_trips/30)` and a 20% minimum heuristic contribution. | AIDR-0002 §§2–2.1 |
| C05 | Safety objective | Added the accepted 300 m/60 s deviation and below-3 km/h/300 s stop thresholds, persist-before-alert behavior, dispatcher/emergency-contact alerts, and Android SMS Intent fallback with live tracking URL. | AIDR-0003 §§2.1–2.3; ADR-0002 §2.3; ADR-0003 §2.3 |
| C06, C20 | Mobile architecture and tools | Selected Flutter 3.24+, Dart 3.5+, Riverpod 2.x, a shared Android/iOS codebase, and Android-first campus trials. | ADR-0003 §§2.1, 3 |
| C07, C17, C21 | Backend architecture, testing activity, tools | Selected Python 3.12 + FastAPI and replaced microservice wording with modular-monolith modules. | ADR-0001 §§2.1, 3 |
| C08, C25 | Database architecture and tools | Selected PostgreSQL 16 + PostGIS 3.4; bounded Redis 7.x to ephemeral GPS cursors and API rate limiting. | ADR-0002 §§2.1–2.3 |
| C13 | Implementation roadmap | Added the dedicated APScheduler 3.x worker, 20:00 provisional run, 22:00 confirmation lock, and 22:15 binding optimization. | ADR-0005 §§2.1–2.2 |
| C14 | Matching success criterion | Added Brier Score below 0.15 and reliability diagrams. | AIDR-0002 §2.2 |
| C15 | Carpooling success criterion | Added at least 65% route-overlap efficiency improvement and lower mean detour than the greedy baseline on synthetic and real campus rosters. | AIDR-0001 §2.3 |
| C16 | Authentication activity | Specified Firebase Phone OTP with FastAPI JWT exchange. | ADR-0001 §2.3 |
| C18–C19 | Web admin activity and date | Specified the Web Admin & Operations Dispatcher Portal using Vite + React + MapLibre GL JS; aligned its tentative date to March 2027. | ADR-0004 §§2.1–2.4 |
| C22 | Programming languages and tools | Replaced Dart/JavaScript wording with Dart/Python/TypeScript for Flutter, FastAPI backend/worker, and Vite + React web admin. | ADR-0001 §2.1; ADR-0004 §2.1; ADR-0005 §2.1 |
| C23 | Geospatial and ML tools | Replaced TensorFlow Lite anomaly wording with deterministic Shapely/PostGIS detection; specified calibrated classifiers for scoring and cancellation risk. | AIDR-0003 §2; AIDR-0002 §2.2 |
| C24 | Roads API role | Restricted road snapping to deferred trip-summary/audit enrichment, never real-time anomaly detection. | AIDR-0003 §2.2 |
| C26 | Google Maps Platform role | Limited the stated role to initial route distance, compatibility analysis, and polyline generation. | `config/project-profile.json` §6; AIDR-0003 §2.2 |

## Explicitly retained

- Cover, student names, registration numbers, contact details, declarations, certificates, and appendix evidence.
- Existing accurate problem statement, related work, citations/references, comparison table, headings, lists, images, hyperlinks, headers/footers, and section/page settings.
- Firebase Authentication and FCM where their accepted roles remain applicable.
- Existing accurate scope and methodology wording; no new sections, diagrams, tables, appendices, deployment claims, cost claims, or proposed-only payment/survey features were added.

The complete location-level audit is retained in `.heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE/change-matrix.md` and `edit-log.json`.
