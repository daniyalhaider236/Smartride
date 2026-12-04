# SmartRide 30% Prototype: Build Roadmap

Prepared 2026-12-04. Demo due **2026-12-14**. Scope: ADR-0006. Working rules: `AGENTS.md`.
Day numbers are targets, not commitments. Items marked **H-n** need a human (section 3).

## 1. The journey being built

Rider: phone OTP → choose role → set weekly commute on a map → confirm tomorrow → see assigned driver → watch the car live → trip completes.
Driver: phone OTP → choose role → set route, seats, time window → see matched riders → share location during the trip → mark arrived, on board, complete.

## 2. Build order

Each step is one or more roadmap tasks, each on its own stacked branch with `design.md`, `verification.md` and a commit.

### Phase A: Foundations (5–6 Dec)

| Step | Task | What I build | Done when |
|---|---|---|---|
| A1 | 1.4 | `packages/contracts/openapi.yaml` for the journey: auth, me/role, commute, availability, confirm/skip, today's trip, location update, trip state. Standard envelopes and error codes | Contract lints clean |
| A2 | 1.8 | `design-system/tokens.json` from FDR-0002 (rider light, driver night) | Contrast pairs rechecked |
| A3 | 1.3, 1.5 | `services/backend` FastAPI skeleton, settings from `.env`, envelope and error middleware, request IDs, health endpoint, adapter interfaces | `GET /health` returns OK |
| A4 | 1.6, 2.x | Alembic baseline and journey schema: users, roles, driver profiles, vehicles, availability, subscriptions with `leg`, daily ride instances, vehicle trips, trip members, trip locations, safety events | Migrations up and down on `Smartride` |
| A5 | 4.1 | `apps/mobile` Flutter project `com.smartride.app`, Riverpod, go_router, folder layout, `google-services.json` in place | Debug build runs on the phone (**H-1, H-2**) |

### Phase B: Identity (6–7 Dec)

| Step | Task | What I build | Done when |
|---|---|---|---|
| B1 | 4.2 | Theme from tokens, base buttons, fields, cards with six states | Screens show no raw colours |
| B2 | 4.9 | Dart client generated from the contract, dio with token refresh, secure storage | Calls reach the backend over `adb reverse` |
| B3 | 2.1, 3.1 | Firebase ID-token verification, user upsert, access and refresh JWTs | Test passes with a real test-number token (**H-3, H-4**) |
| B4 | 4.3, 4.10 | Phone and OTP screens, session restore, role choice, rider and driver shells | Log in on the phone, pick a role, reopen still logged in |

### Phase C: Planning a commute (8–9 Dec)

| Step | Task | What I build | Done when |
|---|---|---|---|
| C1 | 2.3, 3.2, 4.4 | Commute API and screens: map pickup and drop-off (OpenFreeMap), weekdays, morning and return times; daily instances generated | Commute saved and reloaded |
| C2 | 3.9, 4.11 | Driver availability: route points, seats, time window | Driver listed as a candidate |
| C3 | 2.5, 3.3, 4.12 | Confirm or skip tomorrow; 22:00 lock enforced server-side | State changes persist |

### Phase D: Matching (10 Dec)

| Step | Task | What I build | Done when |
|---|---|---|---|
| D1 | 3.10 | Proximity matcher behind the optimiser interface: PostGIS geography distance, seat locking, creates vehicle trips | Unit and database tests pass |
| D2 | 3.6 (minimal) | Scheduled run at 22:15 PKT plus a demo trigger (**H-5**) | Assignment created on demand |
| D3 | 4.13 | Rider sees driver and pickup; driver sees riders and order | Both views agree |

### Phase E: Live trip (11–12 Dec)

| Step | Task | What I build | Done when |
|---|---|---|---|
| E1 | 3.11, 3.4 | Trip states (start, arrived, on board, completed), location ingest over WebSocket, latest position store (**H-6**) | Positions stream to a subscribed client |
| E2 | 4.5 | Location permission, battery-exemption screen, foreground service sending GPS | Pings continue with screen locked (**H-7**) |
| E3 | 4.6 | Rider live map with moving car and stale-signal indicator | Rider sees movement (**H-8**) |
| E4 | 4.14 | Arrive, on board, complete; trip summary | Trip closes on both sides |

### Phase F: Hardening and demo (13–14 Dec)

| Step | Task | What I build | Done when |
|---|---|---|---|
| F1 | 2.8 | Seed script: Lahore test riders, drivers, commutes | Fresh database to demo state in one command |
| F2 | 5.6 | End-to-end run and fixes; demo script | Two clean runs in a row (**H-9**) |
| F3 | 4.7 (optional) | Hold-to-save SOS alert persisted before any notification | Only if F2 is green |

Deferred by ADR-0006: payments, bargaining, SOS delivery to contacts, rider verification, ML, full GA, reassignment, chat, web admin.

## 3. Where a human is needed

| ID | When | What | Why I can't |
|---|---|---|---|
| H-0 | Now | Push, open pull requests, and decide who merges and when; agree that I build both backend and mobile | GitHub account and team agreement |
| H-1 | A5 | Phone connected and unlocked; accept the USB-debugging and install prompts | Physical device |
| H-2 | After A5 | Add the debug SHA-1 and SHA-256 I print to Firebase, then download `google-services.json` again | Firebase console |
| H-3 | B3 | Enable Phone sign-in in Firebase and add test numbers with codes | Firebase console |
| H-4 | B3 | Create a Firebase service-account key and save it outside the repository; tell me only its path | Secret credential |
| H-5 | D2 | How matching is triggered in the demo (my proposal: a developer-only "run matching now" endpoint plus the 22:15 schedule) | ADR-0006 leaves it open |
| H-6 | Before E1 | Live position store: install Redis (Memurai) as ADR-0002 says, or accept a PROPOSED record to keep the latest position in PostgreSQL for the prototype | Amends an accepted record or installs software |
| H-7 | E2 | Grant location "Allow all the time" and battery exemption on the phone | On-device permissions |
| H-8 | E3 | A second device for the rider (phone or emulator), or accept a simulated driver route for the demo | Hardware or demo decision; an emulator also needs disk space on C: |
| H-9 | F2 | Rehearse and approve the demo flow; supervisor-facing wording | Your judgement |
| H-10 | Any time | Product questions that come up beyond ADR-0006 | Requirement decisions |

## 4. How I verify each step

Backend: pytest with the local PostGIS database, including the matcher, seat locking and envelope tests. Mobile: Flutter analyzer, widget tests where useful, and runs on the phone with screenshots taken over USB. Every task records what was and was not verified.

## 5. Main risks to the date

1. Waiting for merges: avoided by stacking branches; merges can catch up later.
2. Firebase setup delays (H-2 to H-4) block login, and everything after it. A temporary development login could keep work moving, but it needs your approval.
3. Live tracking needs H-6 and H-8 settled by 10 December.
4. Disk space on C:, especially if an emulator is used.
5. Untested packages: versions and licences are checked when each is added and logged in `docs/DEPENDENCIES.md`.
