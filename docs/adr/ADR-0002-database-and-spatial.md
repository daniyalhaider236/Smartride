# ADR-0002: Database Engine, Spatial Indexing & Telemetry Caching

- **Status:** ACCEPTED; development and prototype version numbers SUPERSEDED by ADR-0009 (2026-12-04)
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** N/A

---

## 1. Context and Problem Statement
SmartRide relies on geospatial capabilities:
1. Finding carpool candidates whose commute routes intersect within walking distance (300m–500m).
2. Verifying if real-time driver coordinates deviate from the scheduled route corridor (>300m).
3. ACID guarantees when reserving seats to prevent double-booking under concurrent rider confirmations.
4. Handling frequent (3-second) GPS location pings from active drivers without overwhelming disk I/O.

## 2. Decision Outcome
**Chosen Architecture: PostgreSQL 16 with PostGIS 3.4 + Redis 7.x Ephemeral In-Memory Cache**

### 2.1 Spatial Database Engine
- **Engine:** PostgreSQL 16 with PostGIS 3.4 extension.
- **ORM & Driver:** SQLAlchemy 2.0 (asyncio) + `asyncpg` + `GeoAlchemy2`.
- **WKB Codec:** Explicit registration of `asyncpg` geometry WKB codec on database connection initialization to prevent hex-WKB string conversion regressions.

### 2.2 Spatial Indexing & Coordinate Systems
1. **Coordinate Reference System (CRS):**
   - Coordinates stored as `GEOMETRY(Point, 4326)` for raw GPS longitude/latitude.
   - **Non-Negotiable Spatial Correctness Rule:** When calculating buffer distances in meters (e.g. 300m safety corridor), geometries MUST be cast to `geography` or transformed to metric projection `EPSG:3857` before calling `ST_Buffer` or `ST_DWithin`. Buffering EPSG:4326 by a meter integer directly is strictly prohibited.
2. **Spatial Indexes:**
   ```sql
   CREATE INDEX idx_driver_locations_geom ON driver_profiles USING GIST(current_location);
   CREATE INDEX idx_subscriptions_pickup ON recurring_subscriptions USING GIST(pickup_geom);
   CREATE INDEX idx_subscriptions_dropoff ON recurring_subscriptions USING GIST(dropoff_geom);
   CREATE INDEX idx_routes_polyline ON carpool_routes USING GIST(route_line);
   ```

### 2.3 Redis Role & Boundaries (Resource-Disciplined Model)
To prevent the "Cache-as-Database" anti-pattern, Redis 7.x is strictly scoped to two ephemeral responsibilities:
1. **Live GPS Cursor:** High-frequency 3s driver location ingestion via `GEOADD active_drivers <lon> <lat> <driver_id>` with a 30-second TTL to avoid write amplification on PostgreSQL NVMe disks.
2. **API Rate Limiting:** Sliding-window rate limit counters managed via `slowapi`.

**Life-Safety Boundary (Persist-Before-Fanout):**
Redis is NOT the system of record for telemetry or safety events. All SOS alerts, route deviation incidents, and booking states MUST be committed to PostgreSQL before any Redis Pub/Sub message fanout occurs (Amendment A1 / Delta D16).

## 3. Consequences
- **Positive:** Sub-10ms spatial range queries with $O(\log N)$ R-tree traversal; zero disk thrashing from high-frequency GPS pings; full ACID compliance for financial/seat transactions.
- **Negative:** Requires Dockerized PostGIS setup in development rather than vanilla PostgreSQL (addressed in Task-1.2 via `docker-compose.yml`).
