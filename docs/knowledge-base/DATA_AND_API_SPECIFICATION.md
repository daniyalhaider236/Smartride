# Data and API Specification

Tags and source codes: [README.md](README.md). No schema or OpenAPI file exists.

## 1. Approved data rules [A]

- PostgreSQL 16 + PostGIS 3.4 is the system of record (ADR-0002).
- Points stored as `GEOMETRY(Point, 4326)`; metre calculations use `geography` or a metric projection (ADR-0002; see T-01). Register the asyncpg geometry codec.
- Row locks for seat changes; `CHECK (active_seats >= 0 AND active_seats <= vehicle_capacity)`; `UNIQUE (subscription_id, service_date, leg)`; `UNIQUE (ride_instance_id, rider_id)` (DDR-0001).
- Telemetry keeps `event_time` and `received_at`.
- Alembic, expand-contract, tested downgrade.
- `sensitive_access_log(id, actor_id, target_user_id, resource_type, access_reason, accessed_at)`, append-only.

GiST indexes in ADR-0002: `driver_profiles.current_location`, `recurring_subscriptions.pickup_geom` and `.dropoff_geom`, `carpool_routes.route_line`. FYP1 places the last on `carpool_groups`.

## 2. Documented entities

Attributes are merged from Genesis Q5.10, D16/D22 and FINAL diagrams. All are [G] or [D] unless marked.

| Entity | Documented attributes | Name variants |
|---|---|---|
| users | id, role, name, phone, gender, university_id, is_verified, punctuality_score | |
| driver_profiles | user_id, license_no, vehicle_model, capacity, current_location, verification_status | |
| recurring_subscriptions | id, rider_id, start_date, end_date, days_mask, pickup_geom, dropoff_geom, women_only, status | `gender_preference` in FYP1 |
| carpool_groups | id, driver_id, capacity, available_seats, detour_km, gender_filter, route_polyline | `carpool_routes.route_line` [A] |
| daily_ride_instances | id, subscription_id, carpool_group_id, service_date, status, fare_agreed | |
| bookings | id, ride_instance_id, rider_id, status | `carpool_members` (FYP1) |
| telemetry_logs | id, ride_id, location, speed, event_time, received_at, is_anomaly | `trip_telemetry` (adds bearing) |
| trip_anomalies [A name] | ride_id, anomaly_type, state | `safety_events` (D16: type SOS, DEVIATION_ANOMALY, UNSCHEDULED_STOP; location, evidence, severity, status, acked_by); `sos_alerts` (sequence diagram) |
| bidding_sessions | id, ride_id, rider_offer, driver_counter, status | |
| ratings | id, ride_id, rater_id, stars, tags | |
| wallet_ledger | id, ride_id, amount, entry_type, settlement_week | |
| sensitive_access_log [A] | see section 1 | other column sets in Q1.17, D22, Q5.10 |
| job_runs [A name] | id, job_name, severity, ran_at, traceback | |
| carpool_provisional_matches [A name] | none given | |
| carpool_assignments [A name] | none given | |

## 3. Documented relationships

users 1—0..1 driver_profiles; users 1—* subscriptions; driver_profiles 1—* carpool_groups; carpool_groups 1—* daily_ride_instances; subscriptions 1—* daily_ride_instances; daily_ride_instances 1—* bookings, telemetry_logs, anomalies, ratings, wallet entries; daily_ride_instances 1—0..1 bidding_session; users 1—* sensitive_access_log.

## 4. Model defects and gaps [I] (G-02)

| Issue | Effect |
|---|---|
| A ride instance is per subscription (one rider) yet owns many bookings, and telemetry hangs from it. No **vehicle trip** entity. | A shared car's single GPS stream, incidents and lifecycle have no home. |
| `daily_ride_instances` in the ERD has no `leg`, though the approved unique key needs it | Constraint cannot be built from the ERD |
| `carpool_groups` has no service date or leg | Cannot distinguish nights |
| ERD subscription lacks dates and morning/evening times | Instances cannot be generated |
| `ratings` has no ratee | Two-way scoring impossible |
| `users.role` is a single value while one account switches roles | Needs roles set or profiles |
| `available_seats` versus `active_seats` | T-11 |
| `capacity` on both driver and group; no vehicles table | Multiple vehicles, fuel data unsupported |
| Anomaly table is tied to a ride | SOS outside a ride cannot be stored |

Entities needed by documented features but not modelled: vehicles; verification cases and documents; availability windows and corridors; skip and exam exceptions; emergency contacts; device push tokens; refresh-token families; admin accounts; admin action log (Q1.17); chat threads and messages; share-link tokens; notification outbox and delivery attempts; reassignment offers; no-show predictions and risk scores; driver score cache; model registry metadata; ETA segment statistics; ride preferences; fuel index.

## 5. API standards

Success [A shape in PROFILE]:

```json
{"success": true, "data": {}, "meta": {"request_id": "…", "timestamp": "…"}}
```

Error [A] ADR-0001:

```json
{"success": false,
 "error": {"code": "STRING_ENUM_CODE", "message": "…", "details": {}},
 "meta": {"request_id": "…", "timestamp": "…"}}
```

Headers `X-Request-ID` / `X-Correlation-ID`; Pydantic v2 validation; OpenAPI 3.0 as source for generated Dart and TypeScript clients, with Zod derived on web (D6); Bearer token for mobile [P]; origins `localhost:3000`, `127.0.0.1:3000`, `admin.smartride.pk` [P].

## 6. Contracts

### Documented

| Contract | Standing |
|---|---|
| `POST /api/v1/auth/exchange-firebase-token` → access and refresh tokens | [A] |
| `POST /api/v1/safety/sos` | [D] sequence diagram |
| `/ws/driver/track` | [D] FYP1 |
| Nginx routes `/api`, `/ws`, `/admin` | [G] |

The only error code given as an example is `SEAT_CAPACITY_EXCEEDED`. Request and response bodies are undocumented.

### Proposed surface [I] — **not a contract; needs approval**

| Module | Operations |
|---|---|
| auth | refresh, logout, me, role switch |
| verification | upload URL, submit case, status; admin list, reveal, decide |
| subscriptions | CRUD, skip, exam window |
| availability | set, pause |
| rides | list, confirm, skip, cancel, arrive, start, complete, no-show |
| assignments | view, accept backup |
| bidding | open, offer, counter, accept |
| telemetry | stream, batch upload, trip subscribe |
| safety | SOS, anomaly response, contacts, share link |
| messaging | threads, send, call reveal |
| ratings, wallet | submit, ledger |
| admin | alerts transition, fleet, capacity list, fare audit |

WebSocket needs: authentication, per-ride channel authorisation, message types, event IDs for deduplication, reconnect reconciliation from persisted state (D16).

## 7. Storage boundaries

| Data | Store |
|---|---|
| Business, financial, safety records | PostgreSQL |
| Live driver position | Redis, ephemeral |
| Identity documents | Private object storage; keys in database |
| Tokens on device | Secure storage |
| Offline queue and cache | `hive_ce` |
| Models | Versioned `joblib` files with metadata [G] |
| Backups | Compressed dumps offsite |

Retention periods are undefined everywhere (G-13).

## 8. Seed data

`scripts/seed_db.py` (planned): 20 student commuters, 5 verified drivers on Lahore routes, 1 month of history [P]; a 1,000-trip synthetic generator for model training (Genesis Q4.8).
