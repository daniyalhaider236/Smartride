# SmartRide Mobile App: Implementation Sequence and Workflow Gates

Prepared 2026-12-03. Basis: ADR-0001, ADR-0003, ADR-0006, FDR-0002, `roadmap_wbs.md`, `AGENTS.md`, `.heisenberg/`, `core/rules/02` and `05`.

This is a **plan**. Tasks marked *new* were added to `roadmap_wbs.md` (3.9–3.11, 4.9–4.14).

## 1. Gate 0: nothing below starts until these are done

| # | Condition | State on 2026-12-03 (this computer) |
|---|---|---|
| 0.1 | Free disk space for SDKs and build caches | C: about 8 GB free; SDK and build caches pointed at D: (about 15 GB free) |
| 0.2 | Flutter 3.24+ on PATH | **Done:** Flutter 3.44.0 on user PATH |
| 0.3 | Android SDK, platform tools, a real test phone | SDK 36 installed; phone connected; new Google tool says the licence step is no longer needed, Flutter still shows "unknown" |
| 0.4 | Docker (or an agreed substitute, which needs a record) with PostgreSQL 16 + PostGIS | **Database done:** PostgreSQL 18.3 with PostGIS 3.7.0, database `Smartride`, connection verified 2026-12-04 (ADR-0009). Docker deferred; Redis not set up |
| 0.5 | Java 11+ for `openapi-generator-cli` | **Done:** Microsoft OpenJDK 17 in `D:\dev\jdk` |
| 0.6 | Firebase project, phone auth, test numbers | `D:\google-services.json` checked (package `com.smartride.app`); no SHA fingerprint yet; copy into the app at Task-4.1 |
| 0.7 | Map tile provider | **Done:** OpenFreeMap selected for the prototype (ADR-0008); set in `.env` |
| 0.8 | Task-1.1: git repository, `.gitignore`, remote for pull requests | Repository created on `feat/task-1.1-init`; **no commit or remote yet** |
| 0.9 | Decision record for mobile packages not named in any accepted record (routing, Firebase Flutter packages, local notifications, permissions, URL launching) | **Done:** ADR-0007 accepted 2026-12-04; versions still to be checked and pinned in 4.1 |
| 0.10 | Roadmap updated with the *new* tasks below | **Done:** Tasks 3.9–3.11 and 4.9–4.14 added |
| 0.11 | Decision on the 5-file / 300-line limit | **Done:** waived by the owner on 2026-12-04 |

## 2. Prototype sequence (due 2026-12-14)

"Needs" means the listed tasks are **merged**, not merely written.

| Order | Task | Mobile outcome | Do not start until | Done when |
|---|---|---|---|---|
| 1 | 1.4 Contracts | Agreed API for the journey, generated Dart client | 0.5, 0.8 | Contract reviewed by both |
| 2 | 1.8 Tokens | `design-system/tokens.json` from FDR-0002 | 0.8 | No UI task may start before this |
| 3 | 4.1 Scaffold | Flutter project, Riverpod, folder structure | 0.2, 0.3, 0.9, 0.11 | App launches on the phone |
| 4 | 4.2 Theme | Light rider theme, driver night theme, base components with six states | 1.8, 4.1 | No raw colours or sizes in widgets |
| 5 | 4.9 *new* Network and session core | HTTP client, envelopes, token storage and refresh | 1.4, 4.1 | Errors shown from the standard envelope |
| 6 | 4.3 Login | Phone, OTP, token exchange, session restore | 4.2, 4.9, 2.1, 3.1, 0.6 | Test number logs in on the phone |
| 7 | 4.10 *new* Role and shell | Role choice, rider and driver navigation | 4.3 | Both shells reachable |
| 8 | 4.4 Commute setup | Map pickup and drop-off, days, morning and return | 4.10, 2.3, 3.2, 0.7 (ADR-0008) | Commute saved and reloaded |
| 9 | 4.11 *new* Driver availability | Vehicle seats, route, time window | 4.10, a *new* backend availability task | Driver appears as a candidate |
| 10 | 4.12 *new* Confirm or skip | In-app confirmation for tomorrow | 4.4, 2.5, 3.3 plus confirm endpoint | State changes on the server |
| 11 | 4.13 *new* Match result | Rider sees driver; driver sees riders | 4.11, 4.12, a *new* simple matcher task | Both phones show the same trip |
| 12 | 4.5 Driver location | Permissions, battery gate, foreground service | 4.13, 3.4 | Points arrive with screen locked |
| 13 | 4.6 Live tracking | Rider map with moving car | 4.5, 3.4 | Rider sees movement on a second phone |
| 14 | 4.14 *new* Complete trip | Arrive, on board, complete, summary | 4.6, a *new* trip-state backend task | Trip closes on both sides |
| 15 | 5.6 (prototype part) | Full journey rehearsal | All above | Two clean runs in a row |
| optional | 4.7 (basic) | Hold to save SOS alert | 4.13, 2.7, 3.5 | Alert row saved; screen claims nothing more |

Backend tasks also have their own prerequisites: 1.2 and 1.3 before 1.6; 1.6 before 2.1 to 2.7; each 3.x after its 2.x.

### Suggested split and timing (estimate)

| Days | Daniyal (backend) | Umer (mobile) |
|---|---|---|
| 1–2 | 1.1, 1.2, 1.3, 1.4 | Setup, 1.8, 4.1 |
| 3–5 | 1.6, 2.1, 3.1, 2.3, 3.2 | 4.2, 4.9, 4.3, 4.10 |
| 6–8 | Availability, 2.5, 3.3, matcher, 3.4 | 4.4, 4.11, 4.12, 4.13 |
| 9–11 | Trip states, fixes, demo data | 4.5, 4.6, 4.14, 5.6 |

The roadmap assigns 1.7 (CI) to Umer; it is left until after the prototype here, which the team should agree to.

## 3. After the prototype: rest of the mobile app

| Order | Work | Do not start until |
|---|---|---|
| P1 | 1.7 CI gates; hardening of prototype tasks | Prototype shown |
| P2 | Push notifications with Confirm and Skip actions; 22:00 lock behaviour | Worker 3.6, skip rule for return legs (C-04) |
| P3 | Full optimiser results in the app | 5.1, 5.2; objective settled (C-01, B-07) |
| P4 | Driver document capture and status | 2.2, storage setup, privacy and retention policy (G-13) |
| P5 | Rider verification and women-only commute | **B-08 decided** |
| P6 | Full SOS, emergency contacts, SMS fallback | **B-04, B-05, B-06, G-04 decided** |
| P7 | Route "Are you safe?" prompt | 5.4, P6 |
| P8 | Live share link; chat and scoped calling | G-06, G-07 specified |
| P9 | No-show reminder, backup driver offer, reassignment | B-02, G-15, 5.3 |
| P10 | Fare offer, wallet, weekly ledger | **B-02, B-03 decided**, 2.6 |
| P11 | Ratings, grace countdown, exam mode, ETA advice | G-10, G-11 |
| P12 | Offline queue, night-mode trigger, accessibility audit | FDR-0002 open points |
| P13 | 5.6 full run, beta, usability survey, release build | All above |

## 4. How the agentic workflow gates every task

### 4.1 The loop

| Step | Action | Blocks the next step if |
|---|---|---|
| 1 | Previous dependency merged; working tree clean; update `main`; branch `feat/task-X.Y-<slug>` | Dirty tree or unmerged dependency |
| 2 | Confirm one leaf task from the roadmap (the size limit is waived since 2026-12-04) | No task, or scope grows (update roadmap first) |
| 3 | Check an accepted record exists for any new library or pattern | Record missing |
| 4 | Create `.heisenberg/tasks/<id>.json`, status `planned`; read each selected skill in full | Missing skills |
| 5 | Write the pre-edit artifacts in `.heisenberg/artifacts/<id>/` | Any artifact missing |
| 6 | **A person approves the design**; status `approved`, then `implementing` | No approval: no product code |
| 7 | Build only the declared files; a design flaw returns to step 5 | Silent redesign |
| 8 | Status `verifying`; static checks; token and secrets scan; device evidence | Failed check; a failed command halts work for root-cause analysis |
| 9 | Receipt written; status `complete`; run the validator | Validator error |
| 10 | Stage only task files; commit `<type>(<scope>): [Task-X.Y] <summary>`; pull request; **partner reviews and merges** | Unmerged: dependants wait |

Automated tests run only when you ask for them ("run test").

### 4.2 What a Flutter screen task needs

Manifest: `task_type: native-mobile-ui`, `ui_surface: native-mobile-ui`, `platform: flutter`, no style skill.

| Stage | Artifacts |
|---|---|
| Before editing | `understanding.md`, `cs-concepts.md`, `ui-brief.md`, `mobile-flow.md`, `pact-analysis.md`, `mobile-reference-manifest.json`, `mobile-implementation-plan.md`, `design.md`, `backend-requirements.md` |
| Also required by `AGENTS.md` for UI | Outputs of `picasso` (`design-system.md`), `hci-usability-principles`, `task-modeling-goms-klm`, `heuristic-evaluation-audit`, `escher`, `vermeer` |
| Before completion | `mobile-ui-verification.md`, `verification.md`, `ui-verification.md` (Vermeer), receipt |
| Evidence | Screenshots on a small and a large screen, enlarged text, reduced motion where relevant |

Non-UI mobile work (for example network core or location service) uses `feature` or `networking`: `understanding.md`, `design.md`, `cs-concepts.md`, `verification.md`.

Data rule: no silent mock data. A screen may be built against the agreed contract; any missing field is logged in `backend-requirements.md` and raised.

### 4.3 What the workflow does not enforce here

The write-blocking hooks are not wired for Claude Code, so the gates are applied by discipline and the validator. `doctor.py` named in the detailed runbook is not in the repository, and GrapeRoot is optional (`AGENTS.md`).

## 5. Task size limit

The 5-file / 300-line limit was a workflow rule, not a technical one, and was waived by the owner on 2026-12-04. The other gates stay: dependencies merged, design approval, declared files, verification, receipt, validator and partner review. UI tasks still need their artifacts.
