# System Architecture

Tags and source codes: [README.md](README.md). Nothing below is built yet.

## 1. Topology

```mermaid
flowchart LR
  M[Flutter app<br/>rider and driver] -->|HTTPS, WebSocket| N[Nginx TLS]
  W[Web admin<br/>React and MapLibre] -->|HTTPS, WebSocket| N
  N --> API[FastAPI modular monolith]
  API --> PG[(PostgreSQL 16 + PostGIS)]
  API --> R[(Redis 7)]
  API --> S[(Private object storage R2)]
  WK[Worker: APScheduler + process pool] --> PG
  WK --> R
  M --> FB[Firebase Auth]
  API --> FB
  API --> FCM[FCM]
  WK --> FCM
  M --> GM[Google Maps SDK]
  WK -.lazy batch.-> GR[Google Roads API]
```

Basis: ADR-0001 to ADR-0005 [A]; Nginx and R2 are [G]; FCM from the worker follows ADR-0005's schedule table.

## 2. Components

| Component | Technology | Responsibility | Basis |
|---|---|---|---|
| Mobile app | Flutter 3.24+, Dart 3.5+, Riverpod 2.x, feature-first clean architecture, `dio`, `freezed`, `flutter_secure_storage`, `hive_ce`, `google_maps_flutter`, `flutter_foreground_task`, `web_socket_channel` | Rider and driver UI, background GPS, SOS, offline queue | ADR-0003 [A] |
| Backend API | Python 3.12, FastAPI, Uvicorn with `uvloop` | Transactions, REST, WebSockets, auth exchange, real-time anomaly evaluation, safety persistence | ADR-0001, AIDR-0003 [A] |
| Worker | Separate container, APScheduler 3.x, spawn `ProcessPoolExecutor` | Nightly matching, GA, fallback, batch scoring, backup | ADR-0005, AIDR-0002 [A] |
| Database | PostgreSQL 16, PostGIS 3.4, SQLAlchemy 2.0 async, `asyncpg`, GeoAlchemy2, Alembic | System of record and spatial queries | ADR-0002, DDR-0001 [A] |
| Redis | 7.x | Ephemeral GPS cursor, rate limiting (`slowapi`) | ADR-0002 [A]; wider uses unresolved (C-08) |
| Contracts | `packages/contracts`, OpenAPI 3.0, generated Dart and TypeScript clients | Single contract source | ADR-0001 [A]; D6 [G] |
| Web admin | Vite, React 18/19 (D21 pins 19), TypeScript, Tailwind, shadcn/ui, TanStack Query, Zustand, MapLibre GL JS | Verification, fleet map, alert queue | ADR-0004 [A] |
| Object storage | Cloudflare R2, private, 15-minute signed URLs | CNIC and licence files | PROFILE [P]; Genesis Q5.13 |

## 3. The three execution contexts

[I] This separation is the most important structural idea.

| | Transactional backend | Background worker | AI/ML |
|---|---|---|---|
| Runs in | API process | Separate container and process pool | **No separate AI service exists** |
| Timing | Request and stream | Scheduled | Training and batch inference in the worker |
| Work | Booking, auth, telemetry, anomaly rules, SOS | GA, greedy fallback, scoring, snapping | scikit-learn classifiers, DEAP |
| Failure effect | User-facing outage | Next-day roster at risk | Fallback to heuristics |

- Route anomaly detection is **not machine learning**. It is deterministic corridor and stop logic in the backend (AIDR-0003 [A]).
- SOS has no ML dependency anywhere in the documents. This must remain true.
- Live requests read precomputed scores; no model runs on the API hot path (AIDR-0002 §2.3 [A]). Genesis Q4.18 mentions loading models into FastAPI; the ratified record wins.

## 4. Layering and seams

- Core domain in `services/backend/app/domain/` has no vendor SDK dependencies [P].
- Adapters [P]: `IGeocodingProvider` (Google Maps, OpenStreetMap), `IStorageProvider` (S3, local disk), `INotificationProvider` (FCM, mock), `ISMSProvider` (Twilio, Android local intent). The local intent runs on the phone, so it cannot serve as a server adapter [I].
- Planned directories [P]: `services/backend`, `services/worker`, `apps/mobile`, `apps/web-admin`, `packages/contracts`, `design-system/tokens.json`, `services/backend/migrations`.

## 5. Communication

| Path | Mechanism | Notes |
|---|---|---|
| App to API | HTTPS under `/api/v1` | Bearer access token [P] |
| Live telemetry, active trips, bargaining | WebSocket, heartbeat 15 s (ADR-0003) | Genesis domain 05 says 30 s; ADR wins |
| Background wake, reminders, assignment notices | FCM high priority | Best effort (T-14) |
| Web admin session | HttpOnly cookie or in-memory state [P]; Genesis Q1.7 chooses cookie | |
| API and worker | Shared PostgreSQL and Redis; no RPC (ADR-0005) | Event handoff undefined (T-06) |
| Safety events | Commit to PostgreSQL, then fan out (ADR-0002, AIDR-0003) | Invariant |
| Socket scaling | Single-process connection manager; Redis backplane optional (D7) | |

## 6. Telemetry data path

1. Android foreground service samples GPS. Adaptive cadence: 3 s moving (over 20 km/h), 10 s stationary, and on heading change over 15° (Genesis Q2.5). Cadence between 3 and 20 km/h is unstated.
2. Backend validates, records `event_time` and `received_at` (DDR-0001).
3. Live cursor in Redis with 30 s TTL (ADR-0002; implementation issue T-02).
4. Anomaly engine tests raw coordinates against the corridor (AIDR-0003).
5. Incidents commit, then broadcast.
6. Durable history: unresolved (T-03).
7. Roads snapping runs later in batch, for evidence only.

## 7. Nightly schedule (PKT)

| Time | Job | Output | Basis |
|---|---|---|---|
| 20:00 | Provisional matching; rider confirm prompt | `carpool_provisional_matches` | ADR-0005 [A]; D10 |
| 22:00 | Skip lock, silence = confirmed | Locked roster | ADR-0005 [A]; D10 |
| 22:15 | Binding GA, 120 s watchdog, greedy fallback | `carpool_assignments`, push | ADR-0005 [A] |
| before 22:30 | Assignment notices | | ADR-0005 [A] |
| after binding run | ML batch scoring | Precomputed scores | FINAL table 5.4.1 [D] |
| 03:00 | `pg_dump` backup | Offsite compressed | ADR-0005 [A]; Genesis Q5.19 |

Timestamps are stored in UTC [P]; schedules are Pakistan time.

## 8. Deployment

Docker Compose services `postgres`, `redis`, `backend`, `worker`, `web-admin`; development under 1.8 GB RAM; target one Linux VPS (Ubuntu 22.04, 4 vCPU, 8 GB) behind Nginx with TLS 1.3 (Genesis Q5.17, Q5.18, Q5.20) [G]. No hosting provider has been contracted (RECON E1).

## 9. External dependencies and degradation

| Service | Use | Documented fallback |
|---|---|---|
| Google Directions / Distance Matrix | Initial distance and polyline | PostGIS geodesic estimate [P] |
| Google Roads | Post-trip snapping | Not on safety path [A]; OSRM or Valhalla suggested (D11) |
| Google Maps SDK | Mobile map display | None documented |
| Firebase phone auth | OTP | Test numbers; email link (D12) [OPEN C-09] |
| FCM | Push | Next-morning in-app banner (FINAL UC05) |
| OSM-based tiles | Web map | Provider not chosen |
| R2 | Documents | Local disk adapter [P] |
| SMS | Contact alerts | Unresolved (B-04) |
| Weather | No-show feature | No provider documented |
| External Google Maps / Waze | Driver navigation handoff | Genesis Q2.10 |

## 10. Cross-cutting conventions

Unified envelopes (see DATA_AND_API); `X-Request-ID` or `X-Correlation-ID` mapped to `meta.request_id` (ADR-0001); structured JSON logs; secrets, tokens, CNIC and phone numbers kept out of logs [P]; expand-contract reversible migrations (DDR-0001); metric spatial math (ADR-0002, see T-01).
