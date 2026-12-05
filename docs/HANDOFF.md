# SmartRide — Session Handoff (2026-12-05, ~02:50 PKT)

Paste this into a new session. Then read AGENTS.md, CLAUDE.md, docs/adr/ADR-INDEX.md, docs/PROTOTYPE_ROADMAP.md before acting. Verify state with `git status`, `git log`, the validator, and the checks in §10 — do not trust this file blindly.

## 1. Project
SmartRide: recurring-commute scheduling + carpooling for students/office commuters in Lahore (FYP, BS SE, COMSATS Lahore; team Daniyal Haider + Umer Khalid; supervisor Dr. Tahir Maqsood). User = project owner (GitHub `daniyalhaider236`). Folder `D:\UBERMENSCH`, Windows 10, PowerShell + Git Bash.
**Deadline: working 30% prototype of the main journey due 2026-12-14** (ADR-0006): phone OTP login → choose role → set weekly commute on map → confirm/skip tomorrow (22:00 PKT lock, silence = confirmed) → automatic matching (simple proximity matcher; demo trigger = dev endpoint, decision H-5 pending) → driver shares live GPS → rider sees live car → trip completes. Deferred: payments, bargaining, SOS delivery to contacts, rider verification, ML, full DEAP GA, reassignment, chat, web admin. Optional: basic "save SOS alert" if time.

## 2. Stack and decisions (docs/adr is authority)
- Backend: Python 3.12 FastAPI modular monolith (ADR-0001), async SQLAlchemy 2.1 + asyncpg + GeoAlchemy2 + Alembic. Envelopes: success `{success:true,data,meta:{request_id,timestamp}}`, error `{success:false,error:{code,message,details},meta}`.
- DB: **PostgreSQL 18.3 + PostGIS 3.7** locally (ADR-0009 supersedes ADR-0002 version numbers for dev). DB name **`Smartride`** (capital S), owner role `smartride_app` (non-superuser), port 5432, service `postgresql-x64-18`. Metre distances via `::geography` only (never buffer 4326 by metres).
- Redis: **not installed** (deferred; Memurai suggested). Live-position store decision H-6 pending (Redis per ADR-0002 vs PostgreSQL for prototype → needs PROPOSED record + owner acceptance).
- Mobile: Flutter 3.44 / Dart 3.12, **Riverpod pinned 2.6.1** (ADR-0003 says 2.x), go_router 18, dio 5, flutter_secure_storage 11, firebase_core 5.2 / firebase_auth 7.1, generated API client `smartride_api` (openapi-generator 7.28 dart-dio + built_value). App ID `com.smartride.app`, minSdk 26. Android-first.
- Design (FDR-0002): light deep-teal rider theme, dark driver night theme, Plus Jakarta Sans (bundled, OFL), no glass; tokens only (no raw hex/px); six control states; 48 dp. FDR-0001 now web-admin only. Stitch designs = layout reference only (content not adopted).
- Maps (ADR-0008): MapLibre + OpenStreetMap tiles; provider **OpenFreeMap** `https://tiles.openfreemap.org/styles/liberty` (no key). No Google Maps key.
- Packages (ADR-0007, accepted): go_router, firebase_core, firebase_auth, geolocator, permission_handler, url_launcher; later firebase_messaging, flutter_local_notifications. maplibre_gl not yet added (check version/licence first).
- Prototype scope ADR-0006; workflow streamlined (AGENTS.md): agent does design, deps within stack, tests, builds, phone runs, and **all GitHub work (push, PR, merge; no review)** autonomously. Human gates: product decisions, architecture changes, accounts/secrets, installing system software/licences, physical phone actions, destructive/history rewrites.

## 3. Structure (main + current branch)
```
AGENTS.md CLAUDE.md README.md roadmap_wbs.md .gitignore .env.example (.env local, ignored)
docs/  adr/ (ADR-0001..0009, DDR-0001, AIDR-0001..0003, FDR-0001..0002, ADR-INDEX.md)
       knowledge-base/ (12 files; written 12-03, partly stale) PROTOTYPE_ROADMAP.md
       MOBILE_IMPLEMENTATION_SEQUENCE.md MASTER_HANDOFF_PROMPT.md DEPENDENCIES.md design-comparison/
design-system/tokens.json
packages/contracts/ openapi.yaml (v0.1.1) realtime.md generate_dart_client.ps1 clients/dart/ (generated smartride_api)
services/backend/ pyproject.toml alembic.ini migrations/ (1 revision d8be48c6e683) .venv (ignored)
   app/main.py core/{config,envelope,db}.py api/{deps.py, v1/{router,auth,me,schemas}.py}
   services/accounts.py domain/auth/tokens.py adapters/{ports,firebase_identity}.py db/models.py
   tests/{conftest,test_app,test_schema,test_auth}.py
apps/mobile/ pubspec.yaml assets/fonts/ android/ (google-services.json ignored, Google Services plugin 4.6.0)
   lib/main.dart app/{app,router}.dart core/{config/env,network/{api_client,api_failure},session/session_store,
       theme/{tokens.g.dart (generated),app_theme}.dart, widgets/{app_button,app_card,form_page}.dart}
   features/splash, auth/{data/auth_repository, application/session_controller,
       presentation/{welcome,phone,otp,setup,vehicle}_screen}, shell/presentation/{home_shell,account_tab}
   test/ (14 tests)
scripts/ heisenberg_guard.py gen_flutter_tokens.py setup-android-sdk.ps1
.heisenberg/ tasks/ artifacts/ receipts/ (one per task)
```
Governance files: `.heisenberg/`, `.agents/`, `config/`, `core/rules/{03,05}`, `skills/`, `UItasteskills/` (keep paths).

## 4. DONE (merged to main on GitHub daniyalhaider236/Smartride, PRs #1–#11)
- Task-1.1 repo foundation; workflow streamlining (#2, #8).
- 1.4 contract: 21 REST paths + WebSocket messages (realtime.md). 1.8 tokens. 1.3 backend skeleton (envelopes, request IDs, /health, adapter Protocols). 1.6 schema: 12 tables (users, refresh_tokens, driver_profiles, vehicles, driver_availability, recurring_subscriptions, daily_ride_instances, trips, trip_members, trip_locations, safety_events, job_runs) with constraints (uq subscription/date/leg; 0≤active_seats≤capacity; partial uq active trip member per ride; uq trip/device/seq; uq driver/date/leg), GiST indexes; migration up/down tested.
- 4.1 Flutter scaffold (ran on phone). 4.2 themes from tokens + AppButton/AppCard (on phone). 4.9 generated client + secure session + single-flight token refresh interceptor + ApiFailure.
- 3.1 backend auth: `POST /api/v1/auth/exchange-firebase-token|refresh|logout`, `GET/PATCH /api/v1/me`, `GET/PUT /api/v1/me/driver-profile`. HS256 access JWT 15 min (claims sub, role, typ=access, iss=smartride); opaque refresh 30 d stored as SHA-256, single-use rotation, reuse revokes all sessions. Firebase adapter accepts only phone sign-in. 15 backend tests pass.

## 5. IN PROGRESS — Task-4.3 (+4.10) phone login, on branch `feat/task-4.3-phone-login` (NOT pushed/merged)
Commits: e27babc (screens, routing, shells) + b05ee0a (fixes). Manifest status `verifying`.
Device test so far: welcome screen loads from backend. First failure = Firebase SMS region policy (fixed by owner: Pakistan allowed). Second failure "Phone verification could not be confirmed" = backend 401 INVALID_FIREBASE_TOKEN; diagnosed as laptop clock ~27 s behind Google (token "used too early"). Fix: `verify_id_token(..., clock_skew_seconds=60)` in `services/backend/app/adapters/firebase_identity.py`, and rejection reason now logged (`app/api/v1/auth.py`). **Owner has not yet confirmed a successful retry.** Backend may not be running now.
Test number (Firebase test, no SMS): +92 300 4740253, code 679705 — owner types it on the phone.

## 6. LEFT (priority)
1. Finish 4.3: start backend, `adb reverse tcp:8000 tcp:8000`, rebuild/install APK, owner logs in; check `D:\dev\backend.err.log`; screenshot setup → home; update verification.md, status complete; ship (push/PR/merge).
2. Phase C (8–9 Dec): 2.3/3.2/4.4 commutes API + map screen (add maplibre_gl, OpenFreeMap), daily ride instance generation; 3.9/4.11 driver availability; 2.5/3.3/4.12 confirm/skip with 22:00 PKT server lock.
3. Phase D (10 Dec): 3.10 proximity matcher (geography distance, FOR UPDATE seat locking, creates trips/trip_members), 3.6 minimal scheduler 22:15 + dev trigger (H-5), 4.13 match screens.
4. Phase E (11–12 Dec): 3.11 trip states, 3.4 WebSocket location ingest + position (needs H-6), 4.5 driver location (geolocator, permissions, foreground service, battery screen; owner grants permissions), 4.6 rider live map, 4.14 completion. Needs second device or simulated driver (H-8).
5. Phase F (13–14 Dec): 2.8 seed script, 5.6 end-to-end rehearsal, optional 4.7 SOS save.

## 7. Known issues / open
- Firebase login not yet proven end to end (see §5). Laptop clock skew; owner should sync Windows time.
- Claude co-author trailer remains on two early pushed commits (removal needs history rewrite + owner OK). Never add Claude co-author lines (owner preference).
- Disk: C: low (~7 GB); SDK/caches on D: (`D:\dev`).
- Downloads from gradle.org/GitHub are very slow; use parallel ranged downloads + checksum (done for Gradle 9.1.0-bin).
- Phone (Samsung SM-A525F, Android 14) disconnects often; check `adb get-state`.
- Decisions pending: H-5 demo matching trigger, H-6 live position store, H-8 second device/simulated driver, driver night-mode trigger, many product gaps in docs/knowledge-base/OPEN_QUESTIONS_AND_RISKS.md.
- `.env.example` must stay value-free (owner once pasted a password there).

## 8. Conventions
- Branch `feat/task-X.Y-<slug>`; commit `<type>(<scope>): [Task-X.Y] <summary>`; merge commits; per task: manifest + `design.md` + `verification.md` + receipt under `.heisenberg/`; run `python scripts/heisenberg_guard.py validate --workspace .`.
- Secret scan before every push (no .env, google-services.json, admin key, JWT secret, DB password in diff).
- Backend: errors via `AppError(ErrorCode.X, msg)`; responses via `success_body(data, request_id(request))`; vendor SDKs only in `app/adapters/`; tests use FakeIdentity tokens `ok:<uid>:<phone>` with uid prefix `pytest-` (auto-cleaned).
- Mobile: feature-first `lib/features/<f>/{data,application,presentation}`; colours via `AppColors.of(context)`, sizes via `Tokens.*`, text via theme; regenerate tokens `python scripts/gen_flutter_tokens.py`; regenerate API client `packages/contracts/generate_dart_client.ps1` after contract edits (contract first, then backend, then client).
- `.env` keys: DATABASE_URL (postgresql+asyncpg://smartride_app:…@localhost:5432/Smartride), JWT_SECRET (generated), FIREBASE_SERVICE_ACCOUNT_JSON = `D:\secrets\smartride-6d699-firebase-adminsdk-fbsvc-7b23652f89.json`, MAP_STYLE_URL, REDIS_URL empty. Never print values.
- Tools: Flutter `C:\Users\Hp\flutter`, JDK 17 `D:\dev\jdk\jdk-17.0.21.1+2`, Android SDK `D:\dev\android-sdk`, PUB_CACHE `D:\dev\pub-cache`, GRADLE_USER_HOME `D:\dev\gradle`, gh `D:\dev\gh\bin\gh.exe` (logged in), openapi-generator `D:\dev\tools\openapi-generator-cli-7.28.0.jar`, tools venv `D:\dev\venvs\tools`. Firebase project `smartride-6d699`; debug SHA-1 E6:AB:CC:94:C6:2E:D5:37:3D:6E:37:9B:E0:E5:39:83:D9:0D:F9:7C added.

## 9. Key contracts
- Mobile routing: `sessionRedirect(SessionState, location)` in `lib/app/router.dart` (loading/unreachable→`/`; signed out→`/welcome|/phone|/otp`; isNew→`/setup`(+`/vehicle`); else `/rider` or `/driver`).
- User (API): `{id, display_name?, phone_verified, roles:[rider|driver], active_role, is_new, has_driver_profile}`; phone never returned.
- Error codes: VALIDATION_ERROR, UNAUTHENTICATED, TOKEN_EXPIRED, INVALID_FIREBASE_TOKEN, FORBIDDEN, ROLE_REQUIRED, DRIVER_PROFILE_REQUIRED, NOT_FOUND, CONFLICT, CONFIRMATION_LOCKED, INVALID_STATE_TRANSITION, SEAT_CAPACITY_EXCEEDED, OUTSIDE_SERVICE_AREA, RATE_LIMITED, INTERNAL_ERROR.
- Ride vs trip: RideInstance = one rider/date/leg (`daily_ride_instances`); Trip = one vehicle run (`trips` + `trip_members`). Weekday mask bit0=Monday. Local times HH:MM Asia/Karachi; instants UTC.

## 10. Next step
Start backend and phone link, rebuild with the fix, and let the owner log in:
```
# backend (PowerShell)
Start-Process D:\UBERMENSCH\services\backend\.venv\Scripts\python.exe -ArgumentList '-m','uvicorn','app.main:app','--host','127.0.0.1','--port','8000' -WorkingDirectory D:\UBERMENSCH\services\backend -WindowStyle Hidden -RedirectStandardOutput D:\dev\backend.log -RedirectStandardError D:\dev\backend.err.log
D:\dev\android-sdk\platform-tools\adb.exe reverse tcp:8000 tcp:8000
cd D:\UBERMENSCH\apps\mobile; flutter build apk --debug; adb install -r build\app\outputs\flutter-apk\app-debug.apk
```
Then ask the owner to sign in with the test number; on success finish/ship Task-4.3 and begin Phase C (Task-2.3/3.2 commutes).
