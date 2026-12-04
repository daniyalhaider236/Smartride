# Functional Requirements

Tags and source codes: [README.md](README.md).

**Standing:** FR identifiers and wording come from FINAL §2.3, a derived and unratified document (B-01). All are **Planned**; none is implemented or tested. Summaries below are condensed. The Check column is this audit's comparison against higher-authority sources.

## FR01 Authentication and accounts

| ID | Requirement (condensed) | Source | Check |
|---|---|---|---|
| FR01-01 | Register and sign in by Firebase phone OTP; test numbers in development | ADR-0001, D12 | OK; fallback open (C-09) |
| FR01-02 | Exchange Firebase ID token for SmartRide JWT pair (15 min, 30 days), revocable in Redis | ADR-0001, Genesis Q5.11 | Redis use open (C-08) |
| FR01-03 | One app, switch between rider and driver | Genesis Q2.1, ADR-0003 | OK |

## FR02 Driver onboarding and verification

| ID | Requirement | Source | Check |
|---|---|---|---|
| FR02-01 | Guided capture of CNIC, licence, vehicle documents; under 500 KB; signed-URL upload | Genesis Q2.14, Q5.13 | OK |
| FR02-02 | Side-by-side review, approve or reject with canned reasons | Genesis Q1.9 | Reason list incomplete |
| FR02-03 | Every sensitive reveal appended to `sensitive_access_log` | DDR-0001 | OK |

Missing: rider verification (B-08), document expiry and re-verification, vehicle fitness fields, suspension.

## FR03 Recurring subscriptions

| ID | Requirement | Source | Check |
|---|---|---|---|
| FR03-01 | Weekly or monthly subscription: pickup, dropoff, weekdays, morning and evening times | PROP, Genesis Q2.15, Q3.3 | Start/end dates (Q2.15) omitted here |
| FR03-02 | Smart-corner pickup within 200 m | Genesis Q3.11 | OK |
| FR03-03 | Women-only flag enforced at database query level | PROP, Genesis Q3.7 | Verification open |
| FR03-04 | Penalty-free skip up to 12 h before pickup with extension or credit; Exam Mode (2 weeks) | Genesis Q3.8, Q3.18 | Conflicts with 22:00 lock (C-04) |

Missing: pause, edit, cancel, renewal, expiry, holidays.

## FR04 Hybrid driver scoring

| ID | Requirement | Source | Check |
|---|---|---|---|
| FR04-01 | Rule score from overlap, detour, rating, punctuality | Genesis Q4.6 | Differs from AIDR-0002 (C-03) |
| FR04-02 | Calibrated classifier; Brier below 0.15; reliability diagrams | AIDR-0002 | Family differs (C-02) |
| FR04-03 | S = α·Rule + (1−α)·ML, α = max(0.2, 1 − N/30), nightly | AIDR-0002 | OK |

## FR05 Booking, seats, integrity

| ID | Requirement | Source | Check |
|---|---|---|---|
| FR05-01 | Seat reservation in one transaction with `FOR UPDATE` | DDR-0001 | OK |
| FR05-02 | Capacity check; unique (subscription, date, leg) and (ride instance, rider) | DDR-0001 | See T-11 |
| FR05-03 | Expand-contract reversible Alembic migrations | DDR-0001 | An engineering rule, not user function |

Missing: the booking lifecycle itself (B-02), cancellation.

## FR06 Carpool optimisation

| ID | Requirement | Source | Check |
|---|---|---|---|
| FR06-01 | Hard pre-filters: gender, capacity, time window, 1.5 km detour | PROP, AIDR-0001 | AIDR omits time window (T-07) |
| FR06-02 | Integer chromosome; maximise overlap minus detour minus empty seats; P=100, G=50, Pc=0.8, Pm=0.15, k=3 | AIDR-0001, Genesis Q4.1–Q4.4 | **Objective conflicts with AIDR-0001 (C-01)** |
| FR06-03 | 20:00 provisional, 22:00 lock, 22:15 binding | ADR-0005 | OK |
| FR06-04 | Greedy fallback on crash, memory failure or over 120 s; SEV-2; notices before 22:30 | ADR-0005 | Guarantee issue (B-07) |

## FR07 No-show risk

| ID | Requirement | Source |
|---|---|---|
| FR07-01 | Calibrated P(no-show) from lead time, cancellation history, past no-shows, day, time, rain forecast, tenure | PROP, Genesis Q4.9 |
| FR07-02 | At P ≥ 0.65, interactive reminder 60 min before pickup | Genesis Q4.10 |
| FR07-03 | No confirmation in 15 min: pre-alert nearest standby driver | Genesis Q4.10 |

PROP also names driver no-shows in the abstract; no requirement covers predicting them beyond reassignment.

## FR08 Driver reassignment

| ID | Requirement | Source |
|---|---|---|
| FR08-01 | Route not initiated at T−45: alert driver; escalate at T−30 | Genesis Q3.9, Q4.11 |
| FR08-02 | Query top-3 backups; first acceptor takes the subscription for the day | Genesis Q4.11 |
| FR08-03 | None by T−20: surge single broadcast; tell rider | Genesis Q4.11 |

## FR09 Fare negotiation and wallet

| ID | Requirement | Source |
|---|---|---|
| FR09-01 | Show market-fair baseline from distance and fuel use before bids | PROP, Genesis Q3.5 |
| FR09-02 | Rider offer and driver counter; flag over 30% deviation | Genesis Q1.11, Q2.9 |
| FR09-03 | Record agreed fare in simulated escrow wallet and weekly cash ledger | Genesis D4 |

Largely under-specified (B-03, G-09).

## FR10 Tracking and ETA

| ID | Requirement | Source |
|---|---|---|
| FR10-01 | Adaptive GPS through Android foreground service surviving OEM killers | ADR-0003, Genesis Q2.4–Q2.5 |
| FR10-02 | Redis cursor, 30 s TTL, socket fanout; safety state persisted first | ADR-0002 |
| FR10-03 | Departure = arrival − (μ + 1.65σ); browser live share link | Genesis Q4.12, Q3.17 |

## FR11 Route anomaly detection

| ID | Requirement | Source |
|---|---|---|
| FR11-01 | 300 m corridor buffered in a metric system | AIDR-0003, ADR-0002 (T-01) |
| FR11-02 | Deviation after 60 s outside; stop below 3 km/h for 300 s outside scheduled zones | AIDR-0003 |
| FR11-03 | Persist before fanout; snapping only in batch | AIDR-0003 |

Missing: the rider "Are you safe?" prompt (Genesis Q3.14; B-06).

## FR12 Emergency SOS

| ID | Requirement | Source | Check |
|---|---|---|---|
| FR12-01 | 3-second hold or slide, escalating haptics | Genesis Q2.11, Q6.13 | OK |
| FR12-02 | Persist and broadcast to console and contacts with no further action | ADR-0003, A1 | Contact channel open (B-04) |
| FR12-03 | Open pre-filled SMS with tracking link; one-tap police (15); then 30 s "I am safe" countdown | ADR-0003, Genesis Q3.14 | **Countdown misattributed (B-06)** |

## FR13 Dispatcher console

| ID | Requirement | Source |
|---|---|---|
| FR13-01 | Live fleet map; alert queue NEW → ACKNOWLEDGED → INVESTIGATING → RESOLVED | ADR-0004 |
| FR13-02 | HttpOnly SameSite=Strict cookie; roles super_admin, dispatcher, safety_officer | Genesis Q1.7 |
| FR13-03 | Audit every reveal of CNIC, photo, phone; virtualised tables | DDR-0001, Genesis Q1.14 |

Genesis also lists: subscription capacity list, fare audit view, cluster map, CSV export, audio and banner alerts, 60-minute idle expiry (Q1.8, Q1.10–Q1.13; domain 01 Q17) with no FR.

## FR14 Ratings, notifications, punctuality

| ID | Requirement | Source |
|---|---|---|
| FR14-01 | Two-way 5-star ratings with tags feeding scores | Genesis Q3.13 |
| FR14-02 | High-priority push for 20:00 confirmation, assignment notice, safety alerts | Genesis Q2.8, ADR-0005 |
| FR14-03 | 5-minute grace with shared countdown; no-show at 5:01 | Genesis Q3.12 |

## Documented features without a requirement

Driver availability and corridor setup (UC04; Genesis Q3.15), chat and tap-to-call (Q3.16, A2), offline queue (Q2.7, in NFR-03), OEM battery exemption screen (ADR-0003), onboarding slides (Q6.12), ride preferences (Q3.10), badges and discounts (Q3.19), external navigation (Q2.10), emergency contact management.

## Non-functional requirements (FINAL table 2.3.15)

| ID | Area | Target |
|---|---|---|
| NFR-01 | Performance | Anomaly check under 50 ms; 20-candidate scoring under 150 ms; GA under 3.0 s (C-18); spatial queries under 10 ms |
| NFR-02 | Accuracy | Brier under 0.15; anomaly 95%; GA 65% over greedy; ETA 20% fewer late arrivals |
| NFR-03 | Reliability | Assignment before 22:30; persist before fanout; offline queue flushes in order |
| NFR-04 | Security | TLS 1.3; short JWTs; limits 60 pings/min, 10 bids/min, 3 OTPs per 10 min; audit log; women-only rides never expose CNIC, gender or phone |
| NFR-05 | Usability | WCAG 2.2 AA; 48 dp targets; six control states; confirm within 2.0 s KLM; SUS 70; 80% less effort |
| NFR-06 | Cost | Free tiers; one 4 vCPU / 8 GB VPS (C-19) |
| NFR-07 | Maintainability | Generated clients; token-only styling; reversible migrations; correlated logs |
| NFR-08 | Compatibility | Android 8.0, iOS 14.0; Android is the trial target |

None of these targets has been measured. No availability, capacity, retention or recovery-time target exists [OPEN].

## Traceability (corrected view) [I]

| Feature | FR | Use case | Backend (planned task) | Main entities | Mobile surface | External |
|---|---|---|---|---|---|---|
| Auth | 01 | UC01 | auth_identity (2.1, 3.1) | users | Login, OTP, role | Firebase |
| Driver verification | 02 | UC02 | verification (2.2) | driver_profiles, access log | Document capture (no task) | R2 |
| Subscription | 03 | UC03 | subscriptions (2.3, 3.2) | recurring_subscriptions | Schedule, map (4.4) | Maps |
| Availability | none | UC04 | no task | not modelled | Driver availability | |
| Confirm/skip | 03-04, 06-03 | UC05 | rides (3.3) | daily_ride_instances | Notification actions | FCM |
| Matching | 04, 06 | UC06 | worker (3.6, 3.7, 5.1–5.3) | carpool_groups, job_runs | Assignment view | FCM |
| Seats | 05 | none direct | capacity (2.5) | bookings | | |
| No-show | 07 | UC07 | no task | not modelled | Reminder | FCM, weather |
| Reassignment | 08 | UC08 | no task | not modelled | Backup offer | FCM |
| Fare | 09 | UC09 | billing (2.6) | bidding_sessions, wallet_ledger | Bid sheet (no task) | |
| Tracking, ETA | 10 | UC10 | telemetry (3.4; 4.5, 4.6) | telemetry_logs | Live map | Maps |
| Anomaly | 11 | UC11 | corridor (5.4, 2.7) | trip_anomalies | Safety prompt | Roads (batch) |
| SOS | 12 | UC12 | safety (3.5, 3.8, 4.7) | safety event | SOS control | FCM, SMS |
| Dispatch | 13 | UC13 | web (4.8) | alerts, access log | n/a | Tiles |
| Ratings | 14 | UC14 | no task | ratings | Rating sheet | |
