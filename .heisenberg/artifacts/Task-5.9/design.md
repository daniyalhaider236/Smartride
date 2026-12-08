# Task-5.9 design: two-way ratings and punctuality (FR14-01)

Sources:
- final documentation FR14-01;
- UC14 (main flow, alternative "a party may skip", exception "duplicate rejected by the
  unique ride-rater constraint");
- TC-14 steps 1-4;
- ERD figure 3.6.3 (`RATINGS` id, ride_id, rater_id, stars, tags;
  `USERS.punctuality_score`);
- activity and sequence diagrams (POST /api/v1/ratings; nightly batch);
- genesis Q3.13 (two-way 5 stars and tags such as "Always on time", "Clean vehicle" and
  "Late to pickup", feeding the hybrid driver score; consistently late riders get lower
  matching priority);
- AIDR-0002 blend.

This is a new roadmap row. FR14 had no task, so it was added on 2026-12-09 as Task-5.9.
FR14-02 (FCM notices) and FR14-03 (pickup grace countdown) belong to earlier tasks and
are not in scope here.

## Data

- **`ratings` table:**
  - columns: id, ride_id (the rated ride instance), trip_id, rater_id, ratee_id,
    rater_role (rider or driver), stars (1-5), tags (text[]), created_at;
  - `UNIQUE (ride_id, rater_id)` is the documented exception: one rating per party per
    ride. Each ride therefore holds at most two ratings, the rider's of the driver and
    the driver's of the rider;
  - append-only: it reuses the `ledger_no_update` trigger function from Task-2.6.
- **`users.punctuality_score`:** float, not null, default 0.9. This is the rider
  punctuality from the ERD, refreshed nightly.

## Who may rate (API `POST /api/v1/ratings`, `GET /api/v1/ratings/pending`)

- **Allowed:** only on a completed trip, within 7 days of its service date, and only
  for a member who was dropped off (no-shows are not rated; FR07 already records them).
- **Rider:** rates the driver of their own ride, using `ride_id` of their ride.
- **Driver:** rates each rider, using that rider's `ride_id`. The ratee and role are
  derived on the server, never sent by the client.
- **Tags:** chosen from a fixed list per direction. Unknown tags give 422; a duplicate
  rating gives 409.
  - Rider rating a driver: always_on_time, clean_vehicle, safe_driving, friendly,
    late_to_pickup, reckless_driving.
  - Driver rating a rider: always_on_time, polite, late_to_pickup.
- **Skipping:** a party may skip. Nothing blocks trip completion (UC14 alternative flow).
  `pending` lists trips not yet rated so the app can prompt.

## Scores (pure, `app/domain/scoring/ratings.py`)

Smoothed means, so one rating cannot swing a score:

- Driver rating = (sum of stars + 5 × 4.5) / (n + 5), over ratings from the last 90 days.
- Driver punctuality = (on-time + 5 × 0.9) / (n + 5). A rating tagged `late_to_pickup`
  counts as late.
- Rider punctuality = (on-time + 3 × 0.9) / (events + 3). Events are the driver ratings
  of that rider plus the rider's no-shows (trip members with status `no_show`). A late
  tag or a no-show counts as late.
- With no data, the existing defaults stay: 4.5 stars and 0.9.

`driver_scores.refresh_all` (nightly at 22:40) feeds the real driver rating and
punctuality into the rule score and the model features, replacing the constants. A new
step in the same job refreshes `users.punctuality_score` for riders. TC-14 step 4 (alpha
1.0 at 0 trips and 0.2 at 30) is already covered by `driver_score.alpha`, and is
asserted again here.

## Matching priority (genesis Q3.13)

- **`Pair.priority`:** a new field, defaulting to 1.0.
- **Rider priority:** min(1, punctuality_score / 0.9), floored at 0.5. A new or
  punctual rider is exactly 1.0.
- **GA fitness:** the overlap term becomes `priority × w_overlap × overlap`. When seats
  are contested, a habitually late rider loses to a punctual one.
- **Repair and greedy order:** sorted by (options, −priority, index).
- **Unchanged behaviour:** with every priority at 1.0, fitness and order are identical
  to before, so Task-5.2 benchmarks and the existing tests are unchanged.

## Not in scope (product decisions not settled)

These are reported, not built:

- Automatic suspension of "reckless" drivers (Q3.13 states the intent, but no threshold
  is decided).
- The ≥95% punctuality "Green Commute" badge and fare discount.

## Mobile

- **Rating card:** a "Rate your ride" card in Rides (rider) and Trips (driver), from
  `GET /ratings/pending`.
- **Rating sheet:** five stars and tag chips, with a skip option.
- Widget tests.

## Risks

- **Driver scoring time:** driver scoring now reads `ratings` with `GROUP BY` over 90
  days. This is fine at prototype scale. It is indexed on `ratee_id` and `created_at`.
