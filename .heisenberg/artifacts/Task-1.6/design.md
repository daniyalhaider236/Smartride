# Task-1.6 (+ prototype parts of 2.1–2.7) Design: Database Schema

- **Files:** `services/backend/app/db/models.py`, `alembic.ini`, `migrations/` (async env, first revision), `tests/test_schema.py`.
- **Tables (12):** users, refresh_tokens, driver_profiles, vehicles, driver_availability, recurring_subscriptions (API "commute"), daily_ride_instances, trips (shared vehicle trip, ADR-0006), trip_members, trip_locations, safety_events, job_runs.
- **Invariants enforced in the database:** unique (subscription, date, leg); `0 <= active_seats <= capacity`; one active trip membership per ride instance (partial unique index); unique (trip, device, seq) for idempotent location upload; one trip per driver per date and leg; status and leg check constraints.
- **Spatial:** EPSG:4326 points and lines with GiST indexes named as in ADR-0002 where applicable; distances via `::geography`.
- **Telemetry:** `trip_locations` keeps event and receipt times. A separate live-position store (Redis or a table) is left to decision H-6.
- **Refresh tokens:** stored as SHA-256 hashes in PostgreSQL for the prototype (Genesis named Redis; Redis is not installed).
- **Deferred:** sensitive_access_log, verification documents, emergency contacts, ratings, wallet.
