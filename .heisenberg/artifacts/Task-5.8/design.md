# Task-5.8 Automated driver reassignment (FR08, UC08, TC-08)

New roadmap task for documentation FR08-01..03 (final documentation ch.1 table, UC08, activity diagram
fig 3.2.9, TC-08; genesis Q3.9 and Q4.11). ADR-0006 listed reassignment as deferred from the 30% prototype;
the documentation blueprint now governs remaining work, so this is in scope.

## Behaviour

A worker tick every 60 s runs a state machine per trip of today (PKT) that is `planned`, has riders and has
not started. Pickup time T = the earliest planned pickup on the trip.

| When | Condition | Action | State |
|---|---|---|---|
| T-45 | primary has not initiated the route | push `driver_check` to the primary ("Start your route or tap I'm on my way") | `primary_alerted` |
| T-30 | still not initiated | top-3 backups from the hybrid scoring pool get `backup_offer` | `backups_queried` |
| any time | a backup or surge driver accepts first | trip transferred; riders get `driver_changed` with new captain, vehicle and ETA; primary and the other offered drivers told | `reassigned` |
| T-20 | nobody accepted | surge single broadcast: offer to every eligible driver in a wider radius; riders told | `surge` |
| T | nobody accepted after surge | offers withdrawn, riders told no replacement was found; the primary keeps the trip | `unfilled` |
| before acceptance | primary starts the trip or taps "I'm on my way" | assignment retained; offers withdrawn | `primary_resumed` |

"Route initiated" = the trip has started, or the primary tapped "I'm on my way" (`trips.route_confirmed_at`).
The documentation's activity diagram asks "Primary driver confirmed route 45 min before pickup?"; a driver
cannot be expected to have started driving 45 minutes before pickup, so an explicit confirmation counts.

## Backup pool (FR08-02)

Eligible: active user with an active availability on that weekday and an active vehicle; seats
`LEAST(availability, vehicle) >= trip.active_seats`; not the primary, not a rider on the trip; no trip of their
own for that date and leg (`uq_trips_driver_date_leg`); the leg's window contains T (+/- 15 min slack, as in
matching); every rider's pickup and drop-off within 1.5 km of the driver's oriented route and in the right
order (same rules as matching, `geography` metres). Ranked by `driver_scores.rank_candidates` (the Task-5.3
hybrid score) with overlap = mean shared fraction of the driver's line and detour = summed rider detours. Top 3.

Surge (FR08-03): "surge single broadcast" is not defined further and fares are not built, so it means a
priority broadcast to every eligible driver within 5 km of every rider point, with no time-window condition,
nearest first, at most 20, flagged `surge`. No fare multiplier is stored (fares are UC09, not built).

## Transfer (first acceptor wins)

`POST /api/v1/reassignment-offers/{id}/accept` locks the reassignment row and the trip `FOR UPDATE`;
re-checks the offer is open, the state is `backups_queried` or `surge`, pickup is in the future and the driver is
still free; then sets the trip's driver, vehicle, capacity (seat CHECK still holds) and the route line to the new
driver's oriented route, re-orders pickups (matching's `_REORDER`), marks the trip route-confirmed. A second
acceptor gets 409. ETA = max(planned pickup, now + distance from the driver's start to the first pickup at
25 km/h), labelled an estimate.

## Data

- `trips.route_confirmed_at` (nullable).
- `trip_reassignments`: one per trip; state, primary, pickup_at, tier timestamps, new driver, `log` JSONB list
  (the escalation log TC-08 asks for).
- `reassignment_offers`: driver, tier `backup|surge`, rank, score, offered_at, response
  `accepted|declined|withdrawn`, unique (reassignment, driver).
- Outbox kinds: `driver_check`, `backup_offer`, `driver_changed`, `offer_closed`.

## API and app

- `POST /trips/{id}/on-my-way` (trip driver); `POST /trips/{id}/start` also counts as resuming.
- `GET /reassignment-offers` (driver's open offers), `POST .../{id}/accept`, `POST .../{id}/decline`.
- Trip gains `route_check` (true for the primary while asked to confirm).
- Mobile: driver card "Pickup at HH:MM: are you on your way?" and backup offer cards with Accept/Decline.

## Invariants and risks

- Transfer only under row locks; the seat CHECK is untouched (capacity >= active_seats re-checked).
- Notifications go through the outbox in the same transaction (persist-before-fanout).
- Idempotent tick: each tier is stamped; `skip_locked` so two workers never double-escalate.
- Risk: clock granularity of 60 s; tiers fire up to a minute late. Accepted.
