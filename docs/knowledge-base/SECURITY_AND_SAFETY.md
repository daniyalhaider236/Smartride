# Security and Safety

Tags and source codes: [README.md](README.md).

## 1. Authentication

**Mobile [A]:** Firebase phone OTP → ID token → `POST /api/v1/auth/exchange-firebase-token` → backend verifies with Firebase Admin, upserts user by phone, returns SmartRide access and refresh tokens. Stored in secure storage; rotation enabled [P]; 15 min / 30 days with Redis revocation [G]; test numbers and email-link fallback (D12).

**Web admin [P][G]:** FastAPI-issued JWT in HttpOnly, SameSite=Strict cookie; roles super_admin, dispatcher, safety_officer; 60-minute idle expiry. Login credential method undefined (G-14).

## 2. Authorization

| Subject | Rule |
|---|---|
| Rider, driver | Own data and rides; driver features require verification [D] UC04 |
| Women-only | Filtered in the database and API [G] |
| Dispatcher roles | Per-role permissions **not defined**; TC-13 expects 403 for unauthorised reveal |
| Documents | Signed 15-minute URLs; each reveal logged [A][P] |
| Guardian | Unauthenticated bearer link [G] |

[I] Every object access must be checked server-side; an ID must never grant access.

## 3. Sensitive data

Gender, CNIC and location history are sensitive: minimise, encrypt at rest, restrict, log access (D9) [G]. Private storage for documents [P]. Never log passwords, tokens, secrets, CNIC or licence images, phone numbers [P]. FYP1 mentions hashed CNIC [D]. Secrets stay out of client bundles; server variables `DATABASE_URL`, `REDIS_URL`, `JWT_SECRET`, `FIREBASE_SERVICE_ACCOUNT_JSON` [P].

Undefined: consent, retention, deletion, breach handling, legal review (G-13).

## 4. Transport and input

TLS 1.3 at Nginx; parameterised SQL mandatory; sanitise HTML; strip unknown fields; string and file limits [P]; rate limits (60 pings/min, 10 bids/min, 3 OTP per 10 min).

## 5. SOS

### Documented behaviour

| Step | Detail | Standing |
|---|---|---|
| Trigger | Floating red control; 3 s hold or slide; haptic ramp | [G] |
| Vector 1 | WebSocket or HTTPS POST → **persist** → dispatcher console and emergency contacts, no further action | [A] ADR-0003, A1 |
| Vector 2 | Android SMS intent, pre-filled message and tracking URL, rider's SIM | [A] ADR-0003 |
| Extra | One-tap police (15) prompt | [G] |
| Console | Banner, audio, map focus, persistent queue | [A][G] |
| Offline | SMS path; server vector retries on reconnect | [D] UC12 |

### Limits that must be understood

- Vector 1 needs data connectivity at the moment of trigger.
- Vector 2 needs the user to press send (B-05).
- Contacts without the app need SMS or another channel (B-04).
- No ML, worker, Google or Redis dependency may sit between the tap and the committed record.
- The 30-second countdown belongs to anomaly prompts, not SOS (B-06).

### Recommended server sequence [I, needs approval]

1. Authenticate; accept even if ride lookup fails.
2. Insert incident with client-generated idempotency key, location, event time, optional ride; commit.
3. Write outbox rows in the same transaction.
4. Acknowledge the app.
5. Deliver to console, contacts and push; record each attempt; retry.
6. Dispatcher reconciles from the database on reconnect.

Open (G-04, G-05): contacts model, no-ride SOS, driver SOS, cancellation or false alarm, location stream during incident, staffing and escalation time, interim console before March 2027.

## 6. Anomaly safety flow

Corridor or stop rule → commit → dispatcher and commuter notice. Rider prompt "Are you safe?" with 30 s; no answer escalates (Genesis Q3.14). Dispatcher moves NEW → ACKNOWLEDGED → INVESTIGATING → RESOLVED, with audited reveals and rider notice on resolution (UC13).

## 7. Women-only protection

Hard filter before optimisation [A]; separate pool; no broadcast to male drivers; no phone numbers; badge without raw data [G]. It depends on trustworthy verification for **both** riders and drivers, which is missing for riders (B-08). Other leak paths to close [I]: mixed co-riders after reassignment or surge broadcast, share links, chat, admin exports.

## 8. Live location sharing

Documented: browser view with live GPS and ETA, sent as SMS link (Genesis Q3.17). Needed controls [I]: unguessable single-ride token, short expiry, revocation, no third-party scripts, access log.

## 9. Failure behaviour

| Failure | Documented | Gap |
|---|---|---|
| Redis down | System of record unaffected | Live view and rate limiting behaviour |
| Dispatcher socket lost | Reconcile from persisted queue (D16) | |
| API restart | Worker unaffected (ADR-0005) | Anomaly timers (T-04) |
| GA failure | Greedy fallback [A] | Dead worker (T-13) |
| Google outage | Safety path unaffected [A] | Map display |
| FCM miss | Banner next morning (UC05) | Silence = confirmed dispute |
| Phone offline | Encrypted queue (Q2.7) | Rider safety while dark |
| OEM kills GPS | Foreground service and exemption screen (D15) | Server detection of silence |
| Database down | none documented | SOS cannot persist server-side; only device vectors remain |

## 10. Audit and recovery

Append-only sensitive access log [A]; admin action log with diffs and IP (Q1.17); `job_runs` [A]; nightly dumps, database rollback by `alembic downgrade -1` [P]. Backup encryption and restore rehearsal are not specified.

## 11. Open security risks

S-01 to S-08 in [OPEN_QUESTIONS_AND_RISKS.md](OPEN_QUESTIONS_AND_RISKS.md).
