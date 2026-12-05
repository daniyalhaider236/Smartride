"""Run the prototype matcher for one service date and leg(s) (Task-3.10, seat locking from Task-2.5).

Safety invariants (ADR-0002, ADR-0006):
- Distances are measured on `geography` (metres); 4326 geometry is never buffered by a metre value.
- Seats are taken only while the trip row is locked `SELECT ... FOR UPDATE`; the database CHECK
  `0 <= active_seats <= capacity` is the last line of defence.
- Re-running is safe: rides already on a trip are skipped, an existing trip for the driver/date/leg is reused.
"""

import time as clock
import uuid
from datetime import date, datetime

from sqlalchemy import select, text, update
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import DailyRideInstance, JobRun, Trip, TripMember
from app.domain.commutes import recurrence as rec
from app.domain.matching import proximity
from app.services.commutes import ensure_rides, lock_due_rides

_DRIVERS = text("""
SELECT a.driver_id, v.id AS vehicle_id, LEAST(a.seats, v.seats) AS seats,
       CASE WHEN :leg = 'outbound' THEN ST_MakeLine(a.origin_geom, a.destination_geom)
            ELSE ST_MakeLine(a.destination_geom, a.origin_geom) END AS line,
       ST_AsEWKT(CASE WHEN :leg = 'outbound' THEN ST_MakeLine(a.origin_geom, a.destination_geom)
            ELSE ST_MakeLine(a.destination_geom, a.origin_geom) END) AS line_ewkt,
       CASE WHEN :leg = 'outbound' THEN a.outbound_start ELSE a.return_start END AS ws,
       CASE WHEN :leg = 'outbound' THEN a.outbound_end ELSE a.return_end END AS we
FROM driver_availability a
JOIN vehicles v ON v.driver_id = a.driver_id AND v.is_active
WHERE a.is_active AND (a.days_mask & :bit) <> 0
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
       ST_Distance(r.p::geography, dr.line::geography) + ST_Distance(r.d::geography, dr.line::geography) AS detour_m
FROM riders r JOIN drivers dr ON dr.driver_id <> r.rider_id AND dr.ws IS NOT NULL
WHERE r.pickup_time BETWEEN dr.ws - make_interval(mins => :slack) AND dr.we + make_interval(mins => :slack)
  AND ST_DWithin(r.p::geography, dr.line::geography, :radius)
  AND ST_DWithin(r.d::geography, dr.line::geography, :radius)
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


async def _match_leg(session: AsyncSession, service_date: date, leg: str, run_id: uuid.UUID) -> dict:
    bit = 1 << service_date.weekday()
    params = {"d": service_date, "leg": leg, "bit": bit, "radius": proximity.MATCH_RADIUS_M,
              "slack": proximity.WINDOW_SLACK_MIN}
    rows = (await session.execute(_CANDIDATES, params)).all()
    candidates = [proximity.Candidate(r.ride_id, r.driver_id, r.pickup_time, r.detour_m) for r in rows]
    drivers = {r.driver_id: r for r in (await session.execute(_DRIVERS, params)).all()}

    # Seats left = offered seats minus seats already taken on an existing trip for this date and leg.
    existing = {t.driver_id: t for t in (await session.execute(
        select(Trip).where(Trip.service_date == service_date, Trip.leg == leg,
                           Trip.status.in_(("planned", "in_progress"))))).scalars()}
    seats_left = {d: (existing[d].capacity - existing[d].active_seats) if d in existing else drivers[d].seats
                  for d in drivers}
    plan = proximity.assign(candidates, seats_left)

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
    return {"trips_created": created, "riders_assigned": assigned}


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
    for leg in legs:
        got = await _match_leg(session, service_date, leg, run.id)
        totals["trips_created"] += got["trips_created"]
        totals["riders_assigned"] += got["riders_assigned"]
    r = DailyRideInstance
    left = (r.service_date == service_date, r.leg.in_(legs), r.trip_id.is_(None),
            r.status.in_(("scheduled", "confirmed")))
    if rec.is_locked(service_date, now):
        res = await session.execute(update(r).where(*left).values(status="unassigned"))
        totals["riders_unassigned"] = res.rowcount or 0
    else:  # advisory run before the lock: leave unplaced riders open so they can still confirm or skip
        totals["riders_unassigned"] = len((await session.execute(select(r.id).where(*left))).all())
    summary = {"service_date": service_date.isoformat(), **totals, "engine": proximity.ENGINE}
    run.status, run.summary = "succeeded", summary
    run.finished_at = now
    run.duration_ms = int((clock.monotonic() - started) * 1000)
    await session.flush()
    return summary
