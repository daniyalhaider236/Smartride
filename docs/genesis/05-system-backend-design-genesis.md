# ⚙️ Domain 05: System Design, Cloud & Backend Genesis Interview

> **HEISENBERG OS GENESIS SUITE — ARCHITECTURAL SPECIFICATIONS**  
> **Target Surface:** Backend Server, Spatial Database, Real-Time Telemetry Broker, and Cloud Deployment  
> **Downstream Decision Records:** `ADR-0001` (Core Tech Stack), `DDR-0001` (PostGIS Spatial Schema), `ADR-0003` (Database & ORM)  
> **Status:** REVISED BY ARCHITECT (see `00-architect-recommendations.md`) — PENDING HUMAN APPROVAL

---

### Questions & Synthesized Engineering Decisions

#### 1. Backend Architecture Topology
*What overall system architecture will power the SmartRide platform?*
- **Selected Decision:** **Option A: Modular Monolith in Python (FastAPI).**
- **Rationale & Specification:** Avoids premature distributed microservice complexity while enforcing strict Domain-Driven Design (DDD) modular boundaries (`auth`, `subscriptions`, `carpool_optimizer`, `bidding`, `telemetry_anomalies`). All modules share a unified memory pool, database connection pool, and asynchronous Python runtime, eliminating HTTP serialization latency and multi-repo deployment friction.

#### 2. Primary Web & API Framework
*Which framework will serve the core REST endpoints and WebSocket channels?*
- **Selected Decision:** **Option A: Python FastAPI with Uvicorn / Starlette.**
- **Rationale & Specification:** Native asynchronous I/O (`async`/`await`), built-in WebSocket support, automatic OpenAPI 3.0 documentation, and native Pydantic data validation. Directly interfaces with scientific Python libraries (`deap`, `scikit-learn`, `shapely`) without language bridging.
- **⟳ Architect revision (D6 — contracts):** The auto-generated **OpenAPI spec is the single source of truth** for all clients. Generate the TypeScript client/types (`openapi-typescript`) for web and a Dart client (`openapi-generator` / `swagger_parser`) for mobile, and derive Zod validators from it. Both apps and the backend live in a **monorepo** (`apps/mobile`, `apps/web-admin`, `services/backend`, `packages/contracts`) so the two developers share one typed contract and avoid merge collisions.

#### 3. Primary Relational & Geospatial Database
*Which database engine will store users, subscriptions, recurring schedules, and spatial route polylines?*
- **Selected Decision:** **Option A: PostgreSQL 16+ with PostGIS extension.**
- **Rationale & Specification:** PostGIS is the gold standard for geospatial information systems. Provides spatial indexing (GiST R-trees) and built-in geometric algorithms (`ST_DWithin`, `ST_Buffer`, `ST_Intersects`, `ST_LineLocatePoint`) that calculate spatial route overlap and detour thresholds in microseconds directly at the database engine level, backed by ACID transactional guarantees.

#### 4. ORM & Database Migration Tooling
*What ORM / Query Builder and migration tool will be used to govern database schemas?*
- **Selected Decision:** **Option A: SQLAlchemy 2.0 (Async) + GeoAlchemy2 + Alembic for migrations.**
- **Rationale & Specification:** Fully supports asynchronous query execution via `asyncpg`, handles native PostGIS geometry/geography data types via GeoAlchemy2, and Alembic guarantees versioned, auditable, reversible database schema migrations.
- **⟳ R2 (D21):** Known footgun, pre-documented: **asyncpg returns PostGIS geometry as hex-WKB strings** unless a codec is registered. Set up the GeoAlchemy2/asyncpg WKB type decorator once in `core/db.py` and cover it with a round-trip test (write `POINT`, read back, assert coordinates) in the testcontainers suite.

#### 5. Real-Time Telemetry Broker & Cache Layer
*How will high-frequency live driver GPS coordinates ($1\text{ ping/sec}$ per active car) be cached and routed?*
- **Selected Decision:** **Option A: Redis In-Memory Store (Geospatial indexing + Pub/Sub).**
- **Rationale & Specification:** Writing 1-second GPS pings directly to disk-backed PostgreSQL causes write amplification and lock contention. Redis handles spatial locations via `GEOADD` and `GEOSEARCH` in RAM, while Redis Pub/Sub broadcasts coordinate streams to subscribed commuter WebSockets with sub-10ms latency.

#### 6. WebSocket Connection Management & Scaling
*How will the backend maintain persistent WebSocket connections with thousands of mobile devices?*
- **Selected Decision:** **Option A: FastAPI native WebSockets managed by a centralized `ConnectionManager` with heartbeat ping/pong (every 30 seconds).**
- **Rationale & Specification:** Automatically detects dropped connections, reclaims stale memory, and routes messages to subscribed commuter/driver sockets.
- **⟳ Architect revision (D7):** Default to a **single-process in-memory `ConnectionManager`** for the supervisor demo and beta (tens of concurrent devices). The **Redis Pub/Sub backplane** for multi-worker fan-out is retained as **documented optional production hardening** — do not build cross-worker WebSocket fan-out now; it is premature scaling that costs maintenance without demo benefit.
- **⟳ R2 (D16 — safety events are never fire-and-forget):** Redis Pub/Sub is **at-most-once** — a dispatcher with a dropped socket would silently miss a life-safety alert. Therefore **every SOS/anomaly event is persisted to the Postgres `safety_events` table *before* any fan-out**, with the WebSocket push as a latency optimization over a durable queue. On (re)connect, clients reconcile from the persisted alert queue (doc 01·Q8), not from socket memory.

#### 7. Background Task Queue & Asynchronous Workers
*How will heavy, time-consuming operations (DEAP carpooling GA, sending daily email/push notifications, running daily batch scoring) be executed?*
- **Selected Decision:** **Option A: APScheduler + `ProcessPoolExecutor` in a dedicated worker container (Redis retained for cache/geo/queue, not as a Celery broker).**
- **Rationale & Specification:** The DEAP Genetic Algorithm and daily batch driver scoring are CPU-intensive. The worker container isolates these operations off the API event loop, with APScheduler cron jobs executing the provisional 20:00 and final 22:15 carpool clustering runs (doc 04·Q16).
- **⟳ R2 (D17 + A3 — supersedes the Celery choice and the D7 topology note):** Deliberate team call to shrink the operational surface: no broker semantics, no Flower, one less moving part to debug for two people. **Mandatory conditions:** the scheduler runs in a **dedicated `worker` container, never inside the FastAPI process** (an API restart during demo week must not cancel the nightly GA); retries/observability are manual (structured logs + a `job_runs` table); Compose topology stays `postgres, redis, api, worker, web`; decision and tradeoffs recorded in `ADR-0005` (Background Task Runner).

#### 8. Geospatial Indexing Strategy in PostGIS
*Which spatial indexes will be constructed to guarantee sub-10ms spatial queries?*
- **Selected Decision:** **Option A: GiST (Generalized Search Tree) R-Tree indexes on all geometry/geography columns.**
- **Rationale & Specification:**
  ```sql
  CREATE INDEX idx_driver_locations_geom ON driver_profiles USING GIST(current_location);
  CREATE INDEX idx_subscriptions_pickup ON recurring_subscriptions USING GIST(pickup_geom);
  CREATE INDEX idx_subscriptions_dropoff ON recurring_subscriptions USING GIST(dropoff_geom);
  CREATE INDEX idx_routes_polyline ON carpool_routes USING GIST(route_line);
  ```
  Reduces spatial search complexity from $O(N)$ brute-force distance comparisons to $O(\log N)$ R-tree bounding-box traversals.

#### 9. Preventing Seat Overbooking & Concurrency Race Conditions
*When multiple riders request the last available seat in a carpool simultaneously, how is double-booking prevented?*
- **Selected Decision:** **Option A: Pessimistic Row Locking (`SELECT ... FOR UPDATE`) inside an ACID database transaction.**
- **Rationale & Specification:**
  ```python
  async with session.begin():
      carpool = await session.execute(
          select(CarpoolGroup).where(CarpoolGroup.id == carpool_id).with_for_update()
      )
      if carpool.available_seats <= 0:
          raise SeatCapacityExceededError()
      carpool.available_seats -= 1
      session.add(booking)
  ```
  Guarantees that two concurrent booking requests arriving in the exact same millisecond will never oversubscribe vehicle capacity.

#### 10. Database Schema Normalization & Key Entities
*How should the primary domain entities be structured in the relational schema?*
- **Selected Decision:** **Option A: Normalized 3NF Relational Schema with PostGIS geometries:**
  - `users` (id, role, name, phone, gender, university_id, is_verified, punctuality_score)
  - `driver_profiles` (user_id, license_no, vehicle_model, capacity, current_location GEOMETRY)
  - `recurring_subscriptions` (id, rider_id, start_date, end_date, days_mask, pickup_geom, dropoff_geom, status)
  - `carpool_groups` (id, driver_id, capacity, detour_km, gender_filter, route_polyline GEOMETRY)
  - `daily_ride_instances` (id, subscription_id, carpool_group_id, date, status, fare_agreed)
  - `telemetry_logs` (id, ride_id, location GEOMETRY, speed, timestamp, is_anomaly)
  - `bidding_sessions` (id, ride_id, rider_offer, driver_counter, status)
- **⟳ R2 (D16 + D22):** Two additional tables:
  - `safety_events` (id, ride_id, type [`SOS` | `DEVIATION_ANOMALY` | `UNSCHEDULED_STOP`], location GEOMETRY, evidence JSONB, severity, status [`new` | `acknowledged` | `resolved`], acked_by, created_at) — **write-ahead target for all safety alerts before fan-out**; backs the dispatcher alert queue.
  - `sensitive_access_log` (admin_id, record_type [`gender` | `cnic`], record_id, purpose, ip_address, timestamp) — logs every admin *read* of sensitive fields (operationalizes D9; surfaced in the portal per doc 01·Q17).

#### 11. Authentication, Authorization & Token Lifecycle
*What token architecture will secure the REST and WebSocket endpoints?*
- **Selected Decision:** **Option A: Short-lived JWT Access Tokens (15 minutes) + Long-lived Refresh Tokens (30 days) stored in Redis with revocation blacklist.**
- **Rationale & Specification:** Stateless access token verification minimizes database lookups during high-frequency requests. If a user device is reported stolen or an account is compromised, Redis blacklist immediately invalidates the token family.

#### 12. Rate Limiting & Denial-of-Service Defense
*How will public endpoints (bidding, location pinging, OTP login) be protected from abuse?*
- **Selected Decision:** **Option A: Redis-backed sliding-window rate limiter via `slowapi` in FastAPI:**
  - GPS Ping: Max 60 requests/min per driver.
  - Bidding counter-offers: Max 10 bids/min per user.
  - Auth OTP: Max 3 requests/10 mins per phone number/IP.
- **Rationale & Specification:** Prevents battery-draining request spam, protects downstream third-party SMS quotas, and prevents bidding bots.

#### 13. File & Document Storage Architecture
*Where will driver CNIC scans, licenses, and user profile pictures be stored?*
- **Selected Decision:** **Option A: Cloudflare R2 / AWS S3 Object Storage with pre-signed upload URLs and private ACLs.**
- **Rationale & Specification:** Direct browser/mobile upload to S3/R2 eliminates server memory overhead. Government ID documents (CNIC scans) are placed in private buckets and rendered in the admin portal via temporary time-limited pre-signed URLs (valid for 15 minutes).

#### 14. API Error Envelope & Validation Contract
*How will API error responses be formatted to maintain Heisenberg Escher compliance?*
- **Selected Decision:** **Option A: Standardized JSON Envelope across all endpoints:**
  ```json
  {
    "success": false,
    "error": {
      "code": "SEAT_CAPACITY_EXCEEDED",
      "message": "This carpool has reached its maximum passenger capacity of 4.",
      "details": {},
      "timestamp": "2026-09-27T23:00:00Z"
    }
  }
  ```
- **Rationale & Specification:** Consistent structure allows mobile and web clients to display predictable error dialogs and map domain errors directly into UI state machines.

#### 15. Logging, Tracing & Operational Observability
*How will backend requests, AI model latency, and runtime exceptions be monitored?*
- **Selected Decision:** **Option A: Structured JSON Logging (`loguru` / `structlog`) with correlation IDs (`X-Correlation-ID`) traced across HTTP, WebSockets, and Celery jobs.**
- **Rationale & Specification:** Enables end-to-end tracing: a single commuter ride confirmation can be traced from mobile tap $\to$ API gateway $\to$ Celery GA worker $\to$ FCM notification.

#### 16. Database Seed Data & Mock Commute Fixtures
*How will the database be populated with test data for supervisor demonstrations?*
- **Selected Decision:** **Option A: Automated Seeding Script (`scripts/seed_db.py`): Scaffolds 20 student commuters along Lahore routes, 5 verified drivers with varying capacities, and 1 month of historical commute logs.**
- **Rationale & Specification:** Allows instant, reproducible local demonstrations for Dr. Tahir Maqsood and the examination committee with zero manual data entry.

#### 17. Reverse Proxy, SSL & Web Server Gateway
*What web server setup will terminate SSL and proxy traffic in production?*
- **Selected Decision:** **Option A: Nginx reverse proxy running as a Docker container, proxying `/api` to Uvicorn, `/ws` to WebSocket worker, and `/admin` to Vite static build.**
- **Rationale & Specification:** Standard production gateway. Nginx buffers slow clients, enforces TLS 1.3 encryption, and routes requests to internal application containers.

#### 18. Containerization & Local Development Setup
*How should the development and demonstration environment be run on local machines?*
- **Selected Decision:** **Option A: Multi-container `docker-compose.yml` (`postgres`, `redis`, `backend-api`, `ai-worker`, `web-admin`).**
- **Rationale & Specification:** Single command (`docker compose up`) boots the entire backend ecosystem, PostGIS extensions, and Redis cache identically on Windows, Mac, or Linux.

#### 19. Database Backup & Disaster Recovery
*How are critical subscription states and financial audit logs protected?*
- **Selected Decision:** **Option A: Automated nightly `pg_dump` compressed and uploaded to encrypted offsite object storage.**
- **Rationale & Specification:** Simple, robust, low-maintenance backup ensuring zero data loss during testing and migration.

#### 20. Target Deployment & Hosting Platform
*Where will the backend infrastructure be deployed for live evaluation?*
- **Selected Decision:** **Option A: Single Linux VPS (Ubuntu 22.04 LTS, 4 vCPU, 8GB RAM on DigitalOcean / Hetzner) orchestrated via Docker Compose (with local Docker demonstration as backup).**
- **Rationale & Specification:** Provides a live, publicly accessible HTTPS API for the mobile apps during live vehicle tracking tests in Lahore, with complete control over ports and background services.

---

### ⟳ R2 Addendum (D20): Backend Test & CI Strategy

- **Unit/integration:** `pytest` + async `httpx` (`ASGITransport`) against the real app; **PostGIS testcontainers** for every repository/query touching geometry (spatial behavior cannot be mocked honestly — `ST_DWithin`, GiST plans, and the WKB codec round-trip all need real Postgres).
- **Golden-path API test:** register → create subscription → nightly GA job (invoked directly) → confirm ride → stream GPS → trigger deviation → assert `safety_events` row **before** asserting fan-out.
- **GitHub Actions CI** (protected branch, aligns Rule 05 + Heisenberg's "protected CI is the enforcement boundary"):
  1. `pytest` with testcontainers;
  2. **OpenAPI-regen diff check** — regenerate TS/Dart clients; fail if committed clients are stale (mechanically enforces D6);
  3. **anti-slop token lint** (doc 06·Q20) across web + Flutter theme;
  4. Flutter `integration_test` golden path (doc 02 addendum);
  5. Playwright web E2E (doc 01·Q18);
  6. deploy preview build must boot (`docker compose up` healthcheck) before merge.

---
