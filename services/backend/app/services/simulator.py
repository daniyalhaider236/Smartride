"""Development-only simulated driver (ADR-0010 proposal, decision H-8: one phone for the demo).

Drives one trip along its straight route line in about `duration_s` seconds, using the same tracking service a real
driver's app uses: start, a location sample every tick, arrived/onboard at each pickup, dropped_off at each drop-off,
then complete. Runs as an asyncio task inside the development server; never mounted outside development.
"""

import asyncio
import logging
import uuid
from datetime import UTC, datetime

from sqlalchemy import func, select, text, update

from app.core.db import get_sessionmaker
from app.core.envelope import AppError, ErrorCode
from app.db.models import DailyRideInstance, Trip, TripLocation, TripMember, User
from app.services import tracking

log = logging.getLogger("smartride.simulator")
TICK_S = 2.0
DEVICE = "simulator"
_running: dict[uuid.UUID, asyncio.Task] = {}

# Where each rider's pickup and drop-off fall along the trip's route (0..1); return legs run backwards.
_STOPS = text("""
SELECT m.id,
       ST_LineLocatePoint(t.route_line, CASE WHEN t.leg = 'return' THEN s.dropoff_geom ELSE s.pickup_geom END),
       ST_LineLocatePoint(t.route_line, CASE WHEN t.leg = 'return' THEN s.pickup_geom ELSE s.dropoff_geom END)
FROM trip_members m
JOIN trips t ON t.id = m.trip_id
JOIN daily_ride_instances r ON r.id = m.ride_instance_id
JOIN recurring_subscriptions s ON s.id = r.subscription_id
WHERE m.trip_id = :trip AND m.status <> 'removed'
""")
_PATH = text("""
SELECT ST_Y(p), ST_X(p) FROM generate_series(0, :n) AS i,
       LATERAL ST_LineInterpolatePoint((SELECT route_line FROM trips WHERE id = :trip), i::float / :n) AS p
ORDER BY i
""")


def is_running(trip_id: uuid.UUID) -> bool:
    task = _running.get(trip_id)
    return task is not None and not task.done()


async def reset_trip(session, trip: Trip) -> None:
    """Puts a trip back to planned so the demo can be repeated (development only)."""
    await session.execute(update(TripMember).where(TripMember.trip_id == trip.id, TripMember.status != "removed")
                          .values(status="waiting"))
    ride_ids = select(TripMember.ride_instance_id).where(TripMember.trip_id == trip.id,
                                                         TripMember.status != "removed")
    await session.execute(update(DailyRideInstance).where(DailyRideInstance.id.in_(ride_ids))
                          .values(status="assigned"))
    await session.execute(TripLocation.__table__.delete().where(TripLocation.trip_id == trip.id))
    trip.status, trip.started_at, trip.completed_at = "planned", None, None


async def prepare(session, user: User, trip_id: uuid.UUID) -> Trip:
    """Checks the caller may simulate this trip and resets it if it has run before."""
    if is_running(trip_id):
        raise AppError(ErrorCode.CONFLICT, "This trip is already being simulated.")
    trip = await tracking._participant_trip(session, user, trip_id)
    if trip.route_line is None:
        raise AppError(ErrorCode.CONFLICT, "This trip has no route to follow.")
    if trip.status == "cancelled":
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "This trip was cancelled.")
    if trip.status != "planned":
        await reset_trip(session, trip)
    return trip


def launch(trip_id: uuid.UUID, duration_s: float) -> None:
    _running[trip_id] = asyncio.create_task(_drive(trip_id, duration_s))


async def _drive(trip_id: uuid.UUID, duration_s: float) -> None:
    try:
        await drive(trip_id, duration_s, sleep=asyncio.sleep)
    except Exception:  # noqa: BLE001 - a failed demo run must not take the server down
        log.exception("simulated trip %s failed", trip_id)
    finally:
        _running.pop(trip_id, None)


async def drive(trip_id: uuid.UUID, duration_s: float, sleep) -> None:
    maker = get_sessionmaker()
    n = max(4, int(duration_s / TICK_S))
    async with maker() as s:
        trip = await s.get(Trip, trip_id)
        driver = await s.get(User, trip.driver_id)
        stops = (await s.execute(_STOPS, {"trip": trip_id})).all()
        path = (await s.execute(_PATH, {"trip": trip_id, "n": n})).all()
        length_m = (await s.execute(select(func.ST_Length(func.Geography(Trip.route_line)))
                                    .where(Trip.id == trip_id))).scalar_one()
        await tracking.start_trip(s, driver, trip_id, _now(), trip.service_date, any_day=True)
        await s.commit()
    speed = float(length_m) / (n * TICK_S)
    pending = {"arrived": {m: p for m, p, _ in stops}, "dropped_off": {m: d for m, _, d in stops}}
    for i, (lat, lng) in enumerate(path):
        f = i / n
        async with maker() as s:
            await tracking.store_locations(s, driver, trip_id, DEVICE, [{
                "seq": i, "event_time": _now(), "lat": lat, "lng": lng, "speed_mps": speed}], _now())
            for member_id, at in sorted(pending["arrived"].items(), key=lambda kv: kv[1]):
                if at <= f:
                    await tracking.update_member(s, driver, trip_id, member_id, "arrived")
                    await s.commit()
                    await sleep(TICK_S)  # rider walks to the car
                    await tracking.update_member(s, driver, trip_id, member_id, "onboard")
                    del pending["arrived"][member_id]
            for member_id, at in list(pending["dropped_off"].items()):
                if at <= f and member_id not in pending["arrived"]:
                    await tracking.update_member(s, driver, trip_id, member_id, "dropped_off")
                    del pending["dropped_off"][member_id]
            await s.commit()
        await sleep(TICK_S)
    async with maker() as s:
        for member_id in pending["dropped_off"]:  # anyone whose drop-off rounding fell past the end
            if member_id not in pending["arrived"]:
                await tracking.update_member(s, driver, trip_id, member_id, "dropped_off")
        await tracking.complete_trip(s, driver, trip_id, _now())
        await s.commit()


def _now() -> datetime:
    return datetime.now(UTC)
