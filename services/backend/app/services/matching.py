"""Run the carpool matcher for one service date and leg(s) (Task-3.10, GA from Task-5.1, seat locking from Task-2.5).

The genetic algorithm (`deap_ga_v1`, AIDR-0001) plans the assignment in a spawned process under a 120 s watchdog
(Task-3.7). If it crashes, times out or runs out of memory, `greedy_baseline_matcher` plans instead and the run is
logged SEV-2 with the reason (FR06-04, ADR-0005). The roster commits either way.

Safety invariants (ADR-0002, ADR-0006):
- Distances are measured on `geography` (metres); 4326 geometry is never buffered by a metre value.
- Seats are taken only while the trip row is locked `SELECT ... FOR UPDATE`; the database CHECK
  `0 <= active_seats <= capacity` is the last line of defence.
- Re-running is safe: rides already on a trip are skipped, an existing trip for the driver/date/leg is reused.
"""

import logging
import time as clock
import uuid
from datetime import date, datetime

from sqlalchemy import select, text, update
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.envelope import AppError, ErrorCode
from app.db.models import DailyRideInstance, JobRun, Trip, TripMember
from app.domain.commutes import recurrence as rec
from app.domain.matching import ga, proximity
from app.domain.scoring import ratings as rating_rules
from app.services import optimiser_runner, outbox
from app.services.commutes import ensure_rides, lock_due_rides

_DRIVERS = text("""
SELECT a.driver_id, v.id AS vehicle_id, LEAST(a.seats, v.seats) AS seats, a.route_line,
       CASE WHEN :leg = 'outbound' THEN ST_MakeLine(a.origin_geom, a.destination_geom)
            ELSE ST_MakeLine(a.destination_geom, a.origin_geom) END AS line,
       ST_AsEWKT(CASE WHEN :leg = 'outbound' THEN ST_MakeLine(a.origin_geom, a.destination_geom)
            ELSE ST_MakeLine(a.destination_geom, a.origin_geom) END) AS line_ewkt,
       -- Task-3.12: a per-day row for this weekday, when the driver has one, replaces the default windows.
       CASE WHEN w.availability_id IS NULL THEN (CASE WHEN :leg = 'outbound' THEN a.outbound_start ELSE a.return_start END)
            ELSE (CASE WHEN :leg = 'outbound' THEN w.outbound_start ELSE w.return_start END) END AS ws,
       CASE WHEN w.availability_id IS NULL THEN (CASE WHEN :leg = 'outbound' THEN a.outbound_end ELSE a.return_end END)
            ELSE (CASE WHEN :leg = 'outbound' THEN w.outbound_end ELSE w.return_end END) END AS we
FROM driver_availability a
JOIN vehicles v ON v.driver_id = a.driver_id AND v.is_active
LEFT JOIN availability_day_windows w
  ON w.availability_id = a.id AND w.weekday = EXTRACT(ISODOW FROM CAST(:d AS date))::int - 1
WHERE a.is_active AND (a.days_mask & :bit) <> 0
  AND (NOT CAST(:verified_only AS boolean) OR EXISTS (SELECT 1 FROM driver_profiles dp
       WHERE dp.user_id = a.driver_id AND dp.verification_status = 'approved'))  -- FR02: approved drivers only
""")

_CANDIDATES = text("""
WITH riders AS (
  -- On the return leg the rider travels from the commute's drop-off back to its pickup.
  SELECT r.id AS ride_id, r.rider_id, r.pickup_time,
         CASE WHEN r.leg = 'return' THEN s.dropoff_geom ELSE s.pickup_geom END AS p,
         CASE WHEN r.leg = 'return' THEN s.pickup_geom ELSE s.dropoff_geom END AS d
  FROM daily_ride_instances r JOIN recurring_subscriptions s ON s.id = r.subscription_id
  WHERE r.service_date = :d AND r.leg = :leg AND r.status IN ('scheduled', 'confirmed') AND r.trip_id IS NULL
), drivers AS (""" + _DRIVERS.text + """)
SELECT r.ride_id, dr.driver_id, r.pickup_time,
       (SELECT u.punctuality_score FROM users u WHERE u.id = r.rider_id) AS punctuality,
       ST_Distance(r.p::geography, dr.line::geography) + ST_Distance(r.d::geography, dr.line::geography) AS detour_m,
       ST_Length(dr.line::geography)
         * (ST_LineLocatePoint(dr.line, r.d) - ST_LineLocatePoint(dr.line, r.p)) AS overlap_m
FROM riders r JOIN drivers dr ON dr.driver_id <> r.rider_id AND dr.ws IS NOT NULL
WHERE r.pickup_time BETWEEN dr.ws - make_interval(mins => :slack) AND dr.we + make_interval(mins => :slack)
  -- Range filters in projected metres (UTM 43N, Task-2.4) on the stored route, which has the same points in
  -- either direction, so idx_availability_route_utm applies. Detour and overlap above stay on geography.
  AND ST_DWithin(ST_Transform(dr.route_line, 32643), ST_Transform(r.p, 32643), :radius)
  AND ST_DWithin(ST_Transform(dr.route_line, 32643), ST_Transform(r.d, 32643), :radius)
  AND ST_LineLocatePoint(dr.line, r.p) < ST_LineLocatePoint(dr.line, r.d)
""")

_REORDER = text("""
UPDATE trip_members m SET pickup_order = x.rn
FROM (
  SELECT m2.id, row_number() OVER (ORDER BY ST_LineLocatePoint(t.route_line,
         CASE WHEN t.leg = 'return' THEN s.dropoff_geom ELSE s.pickup_geom END), m2.id) AS rn
  FROM trip_members m2
  JOIN trips t ON t.id = m2.trip_id
  JOIN daily_ride_instances r ON r.id = m2.ride_instance_id
  JOIN recurring_subscriptions s ON s.id = r.subscription_id
  WHERE m2.trip_id = :trip AND m2.status <> 'removed'
) x WHERE m.id = x.id
""")


log = logging.getLogger(__name__)


async def _plan(rows, seats_left: dict, service_date: date, leg: str) -> tuple[dict, str, dict]:
    """GA plan under the watchdog, or the greedy baseline plan. Returns (plan, engine, details for the summary)."""
    pairs = [ga.Pair(r.ride_id, r.driver_id, max(r.overlap_m, 0.0), r.detour_m, rating_rules.priority(r.punctuality))
             for r in rows]
    # Reproducible nightly runs: the same date and leg always evolve from the same seed.
    seed = int(service_date.strftime("%Y%m%d")) * 2 + (leg == "return")
    try:
        result = await optimiser_runner.run_isolated(pairs, seats_left, seed)
        return result.plan, ga.ENGINE, {"best_fitness": round(result.fitness, 3),
                                        "generations": max(len(result.convergence) - 1, 0)}
    except Exception as exc:
        reason = exc.reason if isinstance(exc, optimiser_runner.OptimiserFailed) else "error"
        # SEV-2 incident: recorded on the job run below; the dispatcher console (Task-4.8) reads it from there.
        log.warning("GA %s for %s %s (%s); greedy baseline plans instead", reason, service_date, leg, exc)
        return ga.greedy_baseline_matcher(pairs, seats_left), ga.GREEDY_ENGINE, {"fallback": True, "reason": reason}


async def _match_leg(session: AsyncSession, service_date: date, leg: str, run_id: uuid.UUID) -> dict:
    bit = 1 << service_date.weekday()
    params = {"d": service_date, "leg": leg, "bit": bit, "radius": ga.MAX_DETOUR_M,
              "slack": proximity.WINDOW_SLACK_MIN, "verified_only": get_settings().verified_drivers_only}
    rows = (await session.execute(_CANDIDATES, params)).all()
    drivers = {r.driver_id: r for r in (await session.execute(_DRIVERS, params)).all()}

    # Seats left = offered seats minus seats already taken on an existing trip for this date and leg.
    existing = {t.driver_id: t for t in (await session.execute(
        select(Trip).where(Trip.service_date == service_date, Trip.leg == leg,
                           Trip.status.in_(("planned", "in_progress"))))).scalars()}
    seats_left = {d: (existing[d].capacity - existing[d].active_seats) if d in existing else drivers[d].seats
                  for d in drivers}
    plan, engine, details = await _plan(rows, seats_left, service_date, leg)

    created, assigned, touched = 0, 0, set()
    for ride_id, driver_id in plan.items():
        dr = drivers[driver_id]
        res = await session.execute(insert(Trip).values(
            id=uuid.uuid4(), driver_id=driver_id, vehicle_id=dr.vehicle_id, service_date=service_date, leg=leg,
            capacity=dr.seats, route_line=dr.line_ewkt, matching_run_id=run_id,
        ).on_conflict_do_nothing(constraint="uq_trips_driver_date_leg").returning(Trip.id))
        created += 1 if res.first() else 0
        trip = (await session.execute(select(Trip).where(
            Trip.driver_id == driver_id, Trip.service_date == service_date, Trip.leg == leg).with_for_update())
        ).scalar_one()
        ride = (await session.execute(select(DailyRideInstance).where(DailyRideInstance.id == ride_id)
                                      .with_for_update())).scalar_one()
        if ride.trip_id is not None or ride.status not in ("scheduled", "confirmed"):
            continue  # changed since candidates were read
        if trip.active_seats >= trip.capacity:
            continue  # full: seat lock wins over the plan
        trip.active_seats += 1
        session.add(TripMember(trip_id=trip.id, ride_instance_id=ride.id, rider_id=ride.rider_id,
                               pickup_order=trip.active_seats, planned_pickup_time=ride.pickup_time))
        ride.status, ride.trip_id = "assigned", trip.id
        await session.flush()
        assigned += 1
        touched.add(trip.id)
    for trip_id in touched:
        await session.execute(_REORDER, {"trip": trip_id})
    return {"trips_created": created, "riders_assigned": assigned, "engine": engine, "details": details}


async def run_matching(session: AsyncSession, service_date: date, legs: list[str], now: datetime,
                       job_name: str = "matching") -> dict:
    """Match confirmed riders to drivers. After the 22:00 lock, riders left without a seat become `unassigned`."""
    if service_date < rec.local_today(now):
        raise AppError(ErrorCode.VALIDATION_ERROR, "Cannot match a past date.")
    started = clock.monotonic()
    await lock_due_rides(session, now, service_date=service_date)
    await ensure_rides(session, None, service_date, service_date, now)
    run = JobRun(id=uuid.uuid4(), job_name=job_name, service_date=service_date, status="running")
    session.add(run)
    await session.flush()
    totals = {"trips_created": 0, "riders_assigned": 0, "riders_unassigned": 0}
    engines, legs_detail = set(), {}
    for leg in legs:
        got = await _match_leg(session, service_date, leg, run.id)
        totals["trips_created"] += got["trips_created"]
        totals["riders_assigned"] += got["riders_assigned"]
        engines.add(got["engine"])
        legs_detail[leg] = {"engine": got["engine"], **got["details"]}
    r = DailyRideInstance
    left = (r.service_date == service_date, r.leg.in_(legs), r.trip_id.is_(None),
            r.status.in_(("scheduled", "confirmed")))
    if rec.is_locked(service_date, now):
        res = await session.execute(update(r).where(*left).values(status="unassigned"))
        totals["riders_unassigned"] = res.rowcount or 0
        # Binding run: queue the assignment notice in this transaction (FR14-02; sent after commit).
        totals["notices_queued"] = await outbox.assignment_notices(session, service_date, legs)
    else:  # advisory run before the lock: leave unplaced riders open so they can still confirm or skip
        totals["riders_unassigned"] = len((await session.execute(select(r.id).where(*left))).all())
    engine = ga.ENGINE if engines <= {ga.ENGINE} else ga.GREEDY_ENGINE
    summary = {"service_date": service_date.isoformat(), **totals, "engine": engine, "legs": legs_detail}
    run.status, run.summary = "succeeded", summary
    if engine != ga.ENGINE:
        run.severity = "SEV-2"  # the optimiser failed and the greedy baseline planned (FR06-04, ADR-0005)
    run.finished_at = now
    run.duration_ms = int((clock.monotonic() - started) * 1000)
    await session.flush()
    return summary
