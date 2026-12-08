# Task-2.4 verification: PostGIS GiST spatial indexing

Run on 2026-12-08 against the local PostgreSQL 16 + PostGIS database.

## Migration

- Migration `e2a8c4d6f0b1`: ran upgrade, downgrade and upgrade (twice, once per index
  design). Each step was run and checked on its own. Head is `e2a8c4d6f0b1`.
- `alembic check` shows no differences for the new column or the three new indexes.
  It still reports two nullable mismatches from earlier tasks,
  `safety_events.location` and `trips.route_line`. These were not changed here.

## `tests/test_spatial_index.py` (2 tests, pass)

The test seeds 5,000 synthetic drivers (user, profile, vehicle, availability) and
5,000 commutes around Lahore, runs `ANALYZE`, and rolls everything back. Plans and
timings come from server-side `EXPLAIN (ANALYZE, FORMAT JSON)`.

- **Route range query** (routes within 500 m of a point): uses
  `idx_availability_route_utm`. Median of 15 runs is **6.0 ms** with 167 rows, under
  NFR-01's 10 ms.
- **Pickup range query:** uses `idx_subscriptions_pickup_geog`, about 0.2 ms
  (measured in exploration).
- **Nightly matching candidate query** (`_CANDIDATES`): the plan uses
  `idx_availability_route_utm` instead of comparing every rider with every driver.
- **`route_line`:** it equals `ST_MakeLine(origin, destination)` and follows an
  update to the destination.

The first design, a geography expression index on the route, was also measured on the
same data: it gave a median of about 12 ms, which misses NFR-01. See the "Change during
implementation" section of design.md.

## Regression

- `tests/test_matching.py` and `tests/test_reassignment.py` pass unchanged with the new
  filters.
- Full backend suite: **159 passed** in 151 s.

## Not verified

- **Laptop timings:** all timings are from this laptop. Hosted hardware is not chosen
  yet.
- **Synthetic routes:** the seeded routes are straight lines. Real Google route
  polylines (Task-5.5) would have tighter bounding boxes per segment, but have not been
  measured.
