# Task-2.4 design: PostGIS GiST spatial indexing

Sources:
- final documentation NFR-01 ("spatial range queries in under 10 ms via GiST R-trees");
- section 3 data design ("GiST indexes cover driver locations, subscription
  pickup/dropoff and route polylines");
- UC03 step 6;
- ADR-0002 (PostGIS does the matching geometry; metric distances on geography).

## Problem found

The baseline migration created GiST indexes on the raw `geometry(4326)` columns, but no
query can use them:

- **Matching and reassignment** build each driver's line on the fly with
  `ST_MakeLine(origin_geom, destination_geom)` and filter with
  `ST_DWithin(p::geography, line::geography, radius)`. An expression computed per row
  has no index.
- **Geometry vs geography:** a GiST index on `geometry` does not serve a predicate on
  `geography`. The planner falls back to comparing every rider with every driver.

## Change

1. **`driver_availability.route_line`:**
   - a `GEOMETRY(LineString, 4326)` column, `GENERATED ALWAYS AS
     (ST_MakeLine(origin_geom, destination_geom)) STORED`;
   - it is never written by the app, so it cannot drift from the endpoints;
   - GiST index `idx_availability_route_geog` on `(route_line::geography)`.
2. **Geography expression indexes** on `recurring_subscriptions` `(pickup_geom::geography)`
   and `(dropoff_geom::geography)`, for range queries around a rider's points
   (UC03 step 6).
3. **Matching `_CANDIDATES`:**
   - the drivers CTE also exposes `a.route_line`;
   - the two `ST_DWithin` filters use `dr.route_line::geography`. The CTE is inlined, so
     this is the indexed expression;
   - distance does not depend on direction, so the reversed return-leg line gives the
     same answer;
   - `ST_LineLocatePoint` (order along the route) still uses the directional line.
4. **Reassignment `_POOL`:** adds an indexable prefilter in the drivers CTE. A driver's
   route must pass within the radius of the trip's first pickup. The existing `HAVING`
   still checks every member, so results are unchanged.
5. The ORM model declares `route_line` as `Computed(..., persisted=True)` and adds the
   index declarations, so autogenerate stays quiet.
6. The old indexes on the raw geometry columns are kept. They are cheap and serve
   geometry bounding-box queries such as dev tooling and map viewports.

## Invariants

- Metric distances stay on geography. Nothing buffers 4326 geometry by metres.
- Matching results are unchanged. The existing matching and reassignment tests must pass
  untouched.

## Verification plan

- Migration: upgrade, downgrade, upgrade.
- `tests/test_spatial_index.py`:
  - seeds 5,000 synthetic routes around Lahore inside a transaction that is rolled back,
    then runs `ANALYZE`;
  - checks with `EXPLAIN` that the route range query and the rider-point range query use
    the new indexes;
  - checks that a range query runs in under 10 ms (NFR-01; median of several runs);
  - checks that the matching candidate query plan uses `idx_availability_route_geog`.
- Full backend suite.

## Risks

- **Planner choice:** with only a handful of real rows, the planner may still choose a
  sequential scan. That is correct for tiny tables, so the tests check the plan on
  seeded volume.
- **Generated column:** `ST_MakeLine` is IMMUTABLE, so it is allowed in a stored
  generated column.

## Change during implementation: route index in UTM 43N instead of geography

First measurement: 5,000 synthetic straight routes across a 35 x 33 km box over
Lahore, about 17 km on average.

- The geography expression index was used, but the route range query took a median of
  about 12 ms, which misses NFR-01's 10 ms.
- Long diagonal lines have large bounding boxes. About 1,170 candidates reach the exact
  check, and 1,004 of them are removed. The geodesic distance check costs about 10 µs
  per line.

What changed:

- The route index is `idx_availability_route_utm` on `ST_Transform(route_line, 32643)`
  (UTM zone 43N, metres; Lahore is about 66 km from its central meridian).
- The matching range filter runs on that expression. It returns the same 167 rows in
  about 6 ms.
- This follows the project rule "cast to geography or project first". The UTM scale
  error at Lahore is about 0.035%, roughly 0.35 m on the 1 km matching radius.
- Detour and overlap lengths, which feed scoring, stay on geography.
- The reassignment prefilter uses UTM with a 1% margin, so it is never stricter than
  the exact geography check in its `HAVING`.
- Commute pickup and drop-off keep the geography expression indexes. Point range
  queries take about 0.2 ms.
