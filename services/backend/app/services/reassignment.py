"""Automated driver reassignment (Task-5.8; documentation FR08-01..03, UC08, fig 3.2.9, TC-08).

A worker tick every minute walks each of today's planned trips whose driver has not initiated the route:

    T-45  primary_alerted   push the primary: start the route or tap "I'm on my way"        (FR08-01)
    T-30  backups_queried   top-3 backups from the hybrid scoring pool get an offer          (FR08-02)
    T-20  surge             nobody accepted: priority broadcast to every nearby free driver (FR08-03)
    T     unfilled          still nobody: offers withdrawn, riders told; the primary keeps the trip
    any   reassigned        first acceptor takes the trip; riders get the new captain and an ETA
    any   primary_resumed   the primary starts or confirms before anyone accepts: assignment kept

Invariants: the trip changes hands only while the escalation row and the trip are locked FOR UPDATE, so exactly one
acceptor wins; the seat CHECK (active_seats <= capacity) still holds after the swap; every notification goes into
the outbox in the same transaction as the state change; distances are measured on geography (metres).
"""

import uuid
from datetime import datetime, timedelta

from sqlalchemy import func, select, text
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.envelope import AppError, ErrorCode
from app.db.models import ReassignmentOffer, Trip, TripMember, TripReassignment, User, Vehicle
from app.domain.commutes import recurrence as rec
from app.domain.matching import ga, proximity
from app.services import driver_scores, outbox
from app.services.matching import _REORDER
from app.services.trips import first_name

ALERT_BEFORE = timedelta(minutes=45)
BACKUPS_BEFORE = timedelta(minutes=30)
SURGE_BEFORE = timedelta(minutes=20)
TOP_BACKUPS = 3
SURGE_RADIUS_M = 5000.0
SURGE_MAX = 20
ETA_SPEED_MPS = 25_000 / 3600  # 25 km/h, Lahore peak-hour average; the ETA is labelled an estimate
OPEN = ("primary_alerted", "backups_queried", "surge")
OFFERABLE = ("backups_queried", "surge")

_PICKUP = text("""
SELECT min(COALESCE(m.planned_pickup_time, r.pickup_time)) FROM trip_members m
JOIN daily_ride_instances r ON r.id = m.ride_instance_id WHERE m.trip_id = :trip AND m.status <> 'removed'
""")

# Free drivers who could take over the whole trip: same rules as matching (oriented route, 1.5 km detour limit,
# pickup before drop-off, departure window +/- slack), seats for everyone already on the trip, no trip of their own.
_POOL = text("""
WITH pts AS (
  SELECT CASE WHEN t.leg = 'return' THEN s.dropoff_geom ELSE s.pickup_geom END AS p,
         CASE WHEN t.leg = 'return' THEN s.pickup_geom ELSE s.dropoff_geom END AS d
  FROM trips t JOIN trip_members m ON m.trip_id = t.id AND m.status <> 'removed'
  JOIN daily_ride_instances r ON r.id = m.ride_instance_id
  JOIN recurring_subscriptions s ON s.id = r.subscription_id
  WHERE t.id = :trip
), drv AS (
  SELECT a.driver_id, v.id AS vehicle_id, LEAST(a.seats, v.seats) AS seats,
         CASE WHEN :leg = 'outbound' THEN ST_MakeLine(a.origin_geom, a.destination_geom)
              ELSE ST_MakeLine(a.destination_geom, a.origin_geom) END AS line,
         -- Task-3.12: a per-day row for this weekday, when the driver has one, replaces the default windows.
         CASE WHEN w.availability_id IS NULL THEN (CASE WHEN :leg = 'outbound' THEN a.outbound_start ELSE a.return_start END)
              ELSE (CASE WHEN :leg = 'outbound' THEN w.outbound_start ELSE w.return_start END) END AS ws,
         CASE WHEN w.availability_id IS NULL THEN (CASE WHEN :leg = 'outbound' THEN a.outbound_end ELSE a.return_end END)
              ELSE (CASE WHEN :leg = 'outbound' THEN w.outbound_end ELSE w.return_end END) END AS we
  FROM driver_availability a
  JOIN vehicles v ON v.driver_id = a.driver_id AND v.is_active
  LEFT JOIN availability_day_windows w
    ON w.availability_id = a.id AND w.weekday = EXTRACT(ISODOW FROM CAST(:d AS date))::int - 1
  JOIN users u ON u.id = a.driver_id AND u.is_active
  WHERE a.is_active AND (a.days_mask & :bit) <> 0 AND a.driver_id <> :primary
    AND NOT EXISTS (SELECT 1 FROM trips o WHERE o.driver_id = a.driver_id AND o.service_date = :d AND o.leg = :leg)
    -- Indexed prefilter (Task-2.4): the route must pass near one member's pickup; HAVING below checks every member.
    AND ST_DWithin(ST_Transform(a.route_line, 32643), ST_Transform((SELECT p FROM pts LIMIT 1), 32643), :radius * 1.01)
    AND NOT EXISTS (SELECT 1 FROM trip_members m WHERE m.trip_id = :trip AND m.rider_id = a.driver_id)
    AND NOT EXISTS (SELECT 1 FROM reassignment_offers o
                    WHERE o.reassignment_id = :ra AND o.driver_id = a.driver_id)
    AND (NOT CAST(:verified_only AS boolean) OR EXISTS (SELECT 1 FROM driver_profiles dp
       WHERE dp.user_id = a.driver_id AND dp.verification_status = 'approved'))  -- FR02: approved drivers only
)
SELECT drv.driver_id, drv.vehicle_id, drv.seats,
       sum(ST_Distance(pts.p::geography, drv.line::geography)
           + ST_Distance(pts.d::geography, drv.line::geography)) AS detour_m,
       avg(ST_LineLocatePoint(drv.line, pts.d) - ST_LineLocatePoint(drv.line, pts.p)) AS overlap,
       min(ST_Distance(ST_StartPoint(drv.line)::geography, pts.p::geography)) AS start_m
FROM drv CROSS JOIN pts
WHERE drv.seats >= :need
  AND (:surge OR (drv.ws IS NOT NULL AND CAST(:t AS time)
       BETWEEN drv.ws - make_interval(mins => :slack) AND drv.we + make_interval(mins => :slack)))
GROUP BY drv.driver_id, drv.vehicle_id, drv.seats, drv.line
HAVING bool_and(ST_DWithin(pts.p::geography, drv.line::geography, :radius)
                AND ST_DWithin(pts.d::geography, drv.line::geography, :radius)
                AND ST_LineLocatePoint(drv.line, pts.p) < ST_LineLocatePoint(drv.line, pts.d))
""")

_NEW_LINE = text("""
SELECT ST_AsEWKT(CASE WHEN :leg = 'outbound' THEN ST_MakeLine(a.origin_geom, a.destination_geom)
                      ELSE ST_MakeLine(a.destination_geom, a.origin_geom) END) AS line_ewkt,
       ST_Distance((CASE WHEN :leg = 'outbound' THEN a.origin_geom ELSE a.destination_geom END)::geography,
                   (SELECT CASE WHEN :leg = 'return' THEN s.dropoff_geom ELSE s.pickup_geom END
                    FROM trip_members m JOIN daily_ride_instances r ON r.id = m.ride_instance_id
                    JOIN recurring_subscriptions s ON s.id = r.subscription_id
                    WHERE m.trip_id = :trip AND m.status <> 'removed' ORDER BY m.pickup_order LIMIT 1)::geography)
         AS start_m
FROM driver_availability a
WHERE a.driver_id = :driver AND a.is_active AND (a.days_mask & :bit) <> 0
ORDER BY start_m LIMIT 1
""")


def _log(ra: TripReassignment, now: datetime, event: str, **extra) -> None:
    ra.log = [*ra.log, {"at": now.isoformat(), "event": event, **extra}]  # new list: JSONB change is tracked


def _hhmm(at: datetime) -> str:
    return at.astimezone(rec.PKT).strftime("%H:%M")


def initiated(trip: Trip) -> bool:
    return trip.started_at is not None or trip.route_confirmed_at is not None


async def _riders(session: AsyncSession, trip_id: uuid.UUID) -> list[uuid.UUID]:
    return list((await session.execute(select(TripMember.rider_id).where(
        TripMember.trip_id == trip_id, TripMember.status != "removed"))).scalars())


async def _pool(session: AsyncSession, trip: Trip, ra: TripReassignment, surge: bool) -> list:
    at = ra.pickup_at.astimezone(rec.PKT)
    rows = (await session.execute(_POOL, {
        "trip": trip.id, "leg": trip.leg, "bit": 1 << trip.service_date.weekday(), "primary": ra.primary_driver_id,
        "d": trip.service_date, "ra": ra.id, "need": trip.active_seats, "surge": surge, "t": at.time(),
        "slack": proximity.WINDOW_SLACK_MIN, "radius": SURGE_RADIUS_M if surge else ga.MAX_DETOUR_M,
        "verified_only": get_settings().verified_drivers_only})).all()
    best = {}
    for r in rows:  # a driver with two availabilities or vehicles appears once, with their nearest route
        if r.driver_id not in best or r.detour_m < best[r.driver_id].detour_m:
            best[r.driver_id] = r
    return list(best.values())


async def _offer(session: AsyncSession, ra: TripReassignment, trip: Trip, driver_id: uuid.UUID, tier: str,
                 rank: int, score: float | None, distance_m: float, now: datetime) -> None:
    offer = ReassignmentOffer(id=uuid.uuid4(), reassignment_id=ra.id, driver_id=driver_id, tier=tier, rank=rank,
                              score=score, distance_m=distance_m, offered_at=now)
    session.add(offer)
    title = ("Priority ride request" if tier == "surge" else "Backup request") + f": pickup at {_hhmm(ra.pickup_at)}"
    seats = f"{trip.active_seats} rider" + ("s" if trip.active_seats != 1 else "")
    await outbox.enqueue(session, driver_id, "backup_offer", title,
                         f"A SmartRide driver has not started their route. Take over this trip ({seats}, "
                         f"about {distance_m / 1000:.1f} km from you)? First to accept gets it.",
                         f"reassign:{ra.id}:offer:{driver_id}", {"offer_id": str(offer.id), "route": "/rides"},
                         ra.pickup_at)


async def _query_backups(session: AsyncSession, ra: TripReassignment, trip: Trip, now: datetime) -> int:
    pool = await _pool(session, trip, ra, surge=False)
    ranked = await driver_scores.rank_candidates(
        session, [(r.driver_id, max(0.0, min(1.0, float(r.overlap))), float(r.detour_m)) for r in pool])
    by_id = {str(r.driver_id): r for r in pool}
    top = ranked[:TOP_BACKUPS]
    for rank, c in enumerate(top, start=1):
        r = by_id[c["driver_id"]]
        await _offer(session, ra, trip, r.driver_id, "backup", rank, c["score"], float(r.start_m), now)
    ra.state, ra.backups_queried_at = "backups_queried", now
    _log(ra, now, "backups_queried", pool=len(pool),
         backups=[{"driver_id": c["driver_id"], "score": c["score"]} for c in top])
    return len(top)


async def _surge(session: AsyncSession, ra: TripReassignment, trip: Trip, now: datetime) -> int:
    pool = sorted(await _pool(session, trip, ra, surge=True), key=lambda r: (r.start_m, str(r.driver_id)))
    pool = pool[:SURGE_MAX]
    for rank, r in enumerate(pool, start=1):
        await _offer(session, ra, trip, r.driver_id, "surge", rank, None, float(r.start_m), now)
    ra.state, ra.surge_at = "surge", now
    _log(ra, now, "surge_broadcast", drivers=[str(r.driver_id) for r in pool])
    for rider in await _riders(session, trip.id):
        await outbox.enqueue(session, rider, "driver_changed", "Finding you another driver",
                             f"Your driver has not started yet. We have sent your {_hhmm(ra.pickup_at)} ride to "
                             "nearby drivers as a priority request and will tell you who is coming.",
                             f"reassign:{ra.id}:surge:{rider}", {"trip_id": str(trip.id), "route": "/rides"},
                             ra.pickup_at)
    return len(pool)


async def _close_offers(session: AsyncSession, ra: TripReassignment, now: datetime, why: str,
                        keep: uuid.UUID | None = None) -> None:
    offers = (await session.execute(select(ReassignmentOffer).where(
        ReassignmentOffer.reassignment_id == ra.id, ReassignmentOffer.response.is_(None)))).scalars().all()
    for o in offers:
        if o.id == keep:
            continue
        o.response, o.responded_at = "withdrawn", now
        await outbox.enqueue(session, o.driver_id, "offer_closed", "Ride request closed", why,
                             f"reassign:{ra.id}:closed:{o.driver_id}", {"offer_id": str(o.id)}, ra.pickup_at)


async def _unfilled(session: AsyncSession, ra: TripReassignment, trip: Trip, now: datetime) -> None:
    ra.state, ra.closed_at = "unfilled", now
    _log(ra, now, "unfilled")
    await _close_offers(session, ra, now, "This ride request has expired.")
    for rider in await _riders(session, trip.id):
        await outbox.enqueue(session, rider, "driver_changed", "No replacement driver found",
                             "No other driver could take your ride. Your original driver is still assigned; "
                             "contact them or make other plans.", f"reassign:{ra.id}:unfilled:{rider}",
                             {"trip_id": str(trip.id), "route": "/rides"})


async def tick(session: AsyncSession, now: datetime, only_trips: list[uuid.UUID] | None = None) -> dict:
    """Advance every due escalation by one tier. Idempotent: each tier is stamped on the escalation row."""
    today = rec.local_today(now)
    q = (select(Trip).where(Trip.service_date == today, Trip.status == "planned", Trip.active_seats > 0)
         .with_for_update(skip_locked=True))
    if only_trips is not None:
        q = q.where(Trip.id.in_(only_trips))
    counts = {"alerted": 0, "backups_offered": 0, "surge_offered": 0, "unfilled": 0}
    for trip in (await session.execute(q)).scalars().all():
        ra = (await session.execute(select(TripReassignment).where(TripReassignment.trip_id == trip.id)
                                    .with_for_update())).scalar_one_or_none()
        if ra is None:
            if initiated(trip):
                continue
            pickup = (await session.execute(_PICKUP, {"trip": trip.id})).scalar_one()
            if pickup is None:
                continue
            at = datetime.combine(trip.service_date, pickup, tzinfo=rec.PKT)
            if now < at - ALERT_BEFORE or now >= at:
                continue
            ra = TripReassignment(id=uuid.uuid4(), trip_id=trip.id, primary_driver_id=trip.driver_id, pickup_at=at,
                                  state="primary_alerted", primary_alerted_at=now, log=[])
            session.add(ra)
            _log(ra, now, "primary_alerted", driver_id=str(trip.driver_id))
            await outbox.enqueue(session, trip.driver_id, "driver_check", f"Pickup at {_hhmm(at)}: on your way?",
                                 "Your riders are waiting. Start the trip or tap \"I'm on my way\" in SmartRide, "
                                 "or the trip goes to a backup driver in 15 minutes.",
                                 f"reassign:{ra.id}:check", {"trip_id": str(trip.id), "route": "/rides"}, at)
            counts["alerted"] += 1
            continue
        if ra.state not in OPEN:
            continue
        if ra.state == "primary_alerted" and now >= ra.pickup_at - BACKUPS_BEFORE:
            counts["backups_offered"] += await _query_backups(session, ra, trip, now)
        elif ra.state == "backups_queried" and now >= ra.pickup_at - SURGE_BEFORE:
            counts["surge_offered"] += await _surge(session, ra, trip, now)
        elif ra.state == "surge" and now >= ra.pickup_at:
            await _unfilled(session, ra, trip, now)
            counts["unfilled"] += 1
    await session.flush()
    return counts


async def primary_active(session: AsyncSession, trip: Trip, now: datetime) -> None:
    """The primary started the trip or tapped "I'm on my way": any open escalation ends, assignment retained."""
    ra = (await session.execute(select(TripReassignment).where(TripReassignment.trip_id == trip.id)
                                .with_for_update())).scalar_one_or_none()
    if ra is None or ra.state not in OPEN or ra.primary_driver_id != trip.driver_id:
        return
    ra.state, ra.closed_at = "primary_resumed", now
    _log(ra, now, "primary_resumed")
    await _close_offers(session, ra, now, "The original driver is on the way; you are no longer needed. Thank you.")


async def on_my_way(session: AsyncSession, user: User, trip_id: uuid.UUID, now: datetime) -> Trip:
    trip = (await session.execute(select(Trip).where(Trip.id == trip_id).with_for_update())).scalar_one_or_none()
    if trip is None or trip.driver_id != user.id:
        raise AppError(ErrorCode.NOT_FOUND, "Trip not found.")
    if trip.status != "planned":
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "This trip has already started or finished.")
    trip.route_confirmed_at = trip.route_confirmed_at or now
    await primary_active(session, trip, now)
    return trip


async def route_checks(session: AsyncSession, trip_ids: list[uuid.UUID], driver_id: uuid.UUID) -> set[uuid.UUID]:
    """Trips whose driver is being asked to confirm: the app shows "On your way?"."""
    if not trip_ids:
        return set()
    return set((await session.execute(select(TripReassignment.trip_id).where(
        TripReassignment.trip_id.in_(trip_ids), TripReassignment.primary_driver_id == driver_id,
        TripReassignment.state.in_(("primary_alerted", "backups_queried", "surge"))))).scalars())


async def open_offers(session: AsyncSession, user: User, now: datetime) -> list[dict]:
    rows = (await session.execute(
        select(ReassignmentOffer, TripReassignment, Trip)
        .join(TripReassignment, TripReassignment.id == ReassignmentOffer.reassignment_id)
        .join(Trip, Trip.id == TripReassignment.trip_id)
        .where(ReassignmentOffer.driver_id == user.id, ReassignmentOffer.response.is_(None),
               TripReassignment.state.in_(OFFERABLE), TripReassignment.pickup_at > now)
        .order_by(TripReassignment.pickup_at))).all()
    return [offer_view(o, ra, t) for o, ra, t in rows]


def offer_view(o: ReassignmentOffer, ra: TripReassignment, trip: Trip) -> dict:
    return {"id": str(o.id), "trip_id": str(trip.id), "tier": o.tier, "leg": trip.leg,
            "service_date": trip.service_date.isoformat(), "pickup_time": _hhmm(ra.pickup_at),
            "riders": trip.active_seats, "distance_km": round((o.distance_m or 0) / 1000, 1),
            "status": o.response or "open"}


async def _my_offer(session: AsyncSession, user: User, offer_id: uuid.UUID):
    o = await session.get(ReassignmentOffer, offer_id)
    if o is None or o.driver_id != user.id:
        raise AppError(ErrorCode.NOT_FOUND, "Offer not found.")
    ra = (await session.execute(select(TripReassignment).where(TripReassignment.id == o.reassignment_id)
                                .with_for_update())).scalar_one()
    await session.refresh(o)  # read again under the escalation lock
    return o, ra


async def decline(session: AsyncSession, user: User, offer_id: uuid.UUID, now: datetime) -> dict:
    o, ra = await _my_offer(session, user, offer_id)
    if o.response is None:
        o.response, o.responded_at = "declined", now
        _log(ra, now, "declined", driver_id=str(user.id))
    trip = await session.get(Trip, ra.trip_id)
    return offer_view(o, ra, trip)


async def accept(session: AsyncSession, user: User, offer_id: uuid.UUID, now: datetime) -> dict:
    """First acceptor wins: the escalation row is locked, so a second acceptor waits and then sees it closed."""
    o, ra = await _my_offer(session, user, offer_id)
    if o.response is not None or ra.state not in OFFERABLE or now >= ra.pickup_at:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "This ride has already been taken or has expired.",
                       {"state": ra.state})
    trip = (await session.execute(select(Trip).where(Trip.id == ra.trip_id).with_for_update())).scalar_one()
    if trip.status != "planned":
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "This trip has already started.")
    busy = (await session.execute(select(func.count()).select_from(Trip).where(
        Trip.driver_id == user.id, Trip.service_date == trip.service_date, Trip.leg == trip.leg))).scalar_one()
    vehicle = (await session.execute(select(Vehicle).where(Vehicle.driver_id == user.id, Vehicle.is_active,
                                                           Vehicle.seats >= trip.active_seats)
                                     .order_by(Vehicle.seats.desc()).limit(1))).scalar_one_or_none()
    if busy or vehicle is None:
        raise AppError(ErrorCode.CONFLICT, "You already have a trip at this time or no vehicle with enough seats.")
    line = (await session.execute(_NEW_LINE, {"leg": trip.leg, "trip": trip.id, "driver": user.id,
                                              "bit": 1 << trip.service_date.weekday()})).first()
    start_m = float(line.start_m) if line and line.start_m is not None else 0.0
    eta = max(ra.pickup_at, now + timedelta(seconds=start_m / ETA_SPEED_MPS))

    old = trip.driver_id
    trip.driver_id, trip.vehicle_id = user.id, vehicle.id
    trip.capacity = max(vehicle.seats, trip.active_seats)  # seat CHECK: active_seats <= capacity
    trip.route_confirmed_at = now
    if line is not None:
        trip.route_line = line.line_ewkt
    await session.flush()
    if line is not None:
        await session.execute(_REORDER, {"trip": trip.id})

    o.response, o.responded_at = "accepted", now
    ra.state, ra.closed_at, ra.new_driver_id = "reassigned", now, user.id
    _log(ra, now, "reassigned", driver_id=str(user.id), tier=o.tier, eta=eta.isoformat())
    await _close_offers(session, ra, now, "Another driver took this ride. Thank you.", keep=o.id)

    car = f"{vehicle.colour + ' ' if vehicle.colour else ''}{vehicle.make_model} ({vehicle.plate})"
    name = first_name(user)
    for rider in await _riders(session, trip.id):
        await outbox.enqueue(session, rider, "driver_changed", f"New driver: {name}",
                             f"{name} is taking your {_hhmm(ra.pickup_at)} ride in a {car}. Estimated pickup "
                             f"about {_hhmm(eta)}.", f"reassign:{ra.id}:new:{rider}",
                             {"trip_id": str(trip.id), "eta": eta.isoformat(), "route": "/rides"}, ra.pickup_at)
    await outbox.enqueue(session, old, "driver_changed", "Your trip was given to another driver",
                         f"You did not start your {_hhmm(ra.pickup_at)} trip, so a backup driver has taken it.",
                         f"reassign:{ra.id}:primary", {"trip_id": str(trip.id)})
    await session.flush()
    out = offer_view(o, ra, trip)
    out["eta"] = eta.isoformat()
    return out


async def history(session: AsyncSession, trip_id: uuid.UUID) -> dict | None:
    ra = (await session.execute(select(TripReassignment).where(TripReassignment.trip_id == trip_id))
          ).scalar_one_or_none()
    return None if ra is None else {"state": ra.state, "log": ra.log}

