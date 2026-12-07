"""Trip progress and live positions (Task-3.11 / Task-3.4, ADR-0010 proposal: PostgreSQL cursor and polling).

State rules:
- Trip: planned -> in_progress (start) -> completed (complete). Only the trip's driver changes it.
- Member: waiting -> driver_arrived -> onboard -> dropped_off; onboard may skip driver_arrived.
  Completing a trip turns members still waiting into no_show; riders still on board block completion.
- Ride instances follow their member: onboard -> in_progress, dropped_off -> completed, no_show -> cancelled.
Trip and member rows are read FOR UPDATE so two taps cannot race (DDR-0001).
"""

import uuid
from datetime import date, datetime, timedelta

from sqlalchemy import func, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import DailyRideInstance, Trip, TripLocation, TripMember, User
from app.services import anomalies
from app.services.trips import trip_view

MEMBER_STEPS = {  # action -> (allowed current statuses, new status, ride status or None)
    "arrived": (("waiting",), "driver_arrived", None),
    "onboard": (("waiting", "driver_arrived"), "onboard", "in_progress"),
    "dropped_off": (("onboard",), "dropped_off", "completed"),
}
FUTURE_SLACK = timedelta(minutes=2)


async def _driver_trip(session: AsyncSession, user: User, trip_id: uuid.UUID) -> Trip:
    trip = (await session.execute(select(Trip).where(Trip.id == trip_id).with_for_update())).scalar_one_or_none()
    if trip is None:
        raise AppError(ErrorCode.NOT_FOUND, "Trip not found.")
    if trip.driver_id != user.id:
        raise AppError(ErrorCode.FORBIDDEN, "Only this trip's driver can do that.")
    return trip


def _need(trip: Trip, status: str, message: str) -> None:
    if trip.status != status:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, message, {"trip_status": trip.status})


async def _set_ride(session: AsyncSession, member: TripMember, status: str) -> None:
    ride = await session.get(DailyRideInstance, member.ride_instance_id, with_for_update=True)
    if ride is not None:
        ride.status = status


async def start_trip(session: AsyncSession, user: User, trip_id: uuid.UUID, now: datetime,
                     today: date, any_day: bool = False) -> dict:
    trip = await _driver_trip(session, user, trip_id)
    _need(trip, "planned", "This trip has already started or finished.")
    if not any_day and trip.service_date != today:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "A trip can only be started on its day.",
                       {"service_date": trip.service_date.isoformat()})
    trip.status, trip.started_at = "in_progress", now
    await session.flush()
    return await trip_view(session, trip, user.id)


async def update_member(session: AsyncSession, user: User, trip_id: uuid.UUID, member_id: uuid.UUID,
                        action: str) -> dict:
    trip = await _driver_trip(session, user, trip_id)
    _need(trip, "in_progress", "Start the trip first.")
    member = (await session.execute(select(TripMember).where(
        TripMember.id == member_id, TripMember.trip_id == trip.id, TripMember.status != "removed")
        .with_for_update())).scalar_one_or_none()
    if member is None:
        raise AppError(ErrorCode.NOT_FOUND, "Rider not found on this trip.")
    allowed, new, ride_status = MEMBER_STEPS[action]
    if member.status not in allowed:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, f"Cannot mark '{action}' now.",
                       {"member_status": member.status})
    member.status = new
    if ride_status:
        await _set_ride(session, member, ride_status)
    await session.flush()
    return await trip_view(session, trip, user.id)


async def complete_trip(session: AsyncSession, user: User, trip_id: uuid.UUID, now: datetime) -> dict:
    trip = await _driver_trip(session, user, trip_id)
    _need(trip, "in_progress", "Only a trip in progress can be completed.")
    members = (await session.execute(select(TripMember).where(
        TripMember.trip_id == trip.id, TripMember.status != "removed").with_for_update())).scalars().all()
    if any(m.status == "onboard" for m in members):
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "Drop off every rider before completing the trip.")
    for m in members:
        if m.status in ("waiting", "driver_arrived"):
            m.status = "no_show"
            await _set_ride(session, m, "cancelled")
    trip.status, trip.completed_at = "completed", now
    await session.flush()
    return await trip_view(session, trip, user.id)


async def store_locations(session: AsyncSession, user: User, trip_id: uuid.UUID, device_id: str,
                          samples: list[dict], now: datetime) -> dict:
    trip = await session.get(Trip, trip_id)
    if trip is None:
        raise AppError(ErrorCode.NOT_FOUND, "Trip not found.")
    if trip.driver_id != user.id:
        raise AppError(ErrorCode.FORBIDDEN, "Only this trip's driver can share its location.")
    _need(trip, "in_progress", "Location is accepted only while the trip is in progress.")
    good = [s for s in samples if s["event_time"] <= now + FUTURE_SLACK]
    accepted = 0
    if good:
        rows = [{"trip_id": trip.id, "device_id": device_id, "seq": s["seq"],
                 "location": f"SRID=4326;POINT({s['lng']} {s['lat']})", "accuracy_m": s.get("accuracy_m"),
                 "speed_mps": s.get("speed_mps"), "heading_deg": s.get("heading_deg"),
                 "event_time": s["event_time"], "received_at": now} for s in good]
        result = await session.execute(insert(TripLocation).values(rows)
                                       .on_conflict_do_nothing(constraint="uq_trip_locations_device_seq")
                                       .returning(TripLocation.id))
        accepted = len(result.all())
    if accepted:
        # Safety check on every new fix; incidents commit with this upload, before any fanout (Task-5.4).
        await anomalies.check_trip(session, trip, now)
    return {"accepted": accepted, "duplicates": len(good) - accepted, "rejected": len(samples) - len(good)}


async def _participant_trip(session: AsyncSession, user: User, trip_id: uuid.UUID) -> Trip:
    trip = await session.get(Trip, trip_id)
    if trip is None:
        raise AppError(ErrorCode.NOT_FOUND, "Trip not found.")
    if trip.driver_id != user.id:
        member = (await session.execute(select(TripMember.id).where(
            TripMember.trip_id == trip.id, TripMember.rider_id == user.id, TripMember.status != "removed"))).first()
        if member is None:
            raise AppError(ErrorCode.FORBIDDEN, "You are not on this trip.")
    return trip


async def latest_position(session: AsyncSession, trip_id: uuid.UUID) -> dict | None:
    """Live cursor (ADR-0010): newest sample by device fix time, so late uploads never move it backwards."""
    loc = TripLocation
    row = (await session.execute(
        select(func.ST_Y(loc.location), func.ST_X(loc.location), loc.heading_deg, loc.speed_mps,
               loc.event_time, loc.received_at)
        .where(loc.trip_id == trip_id).order_by(loc.event_time.desc(), loc.id.desc()).limit(1))).first()
    if row is None:
        return None
    return {"trip_id": str(trip_id), "lat": row[0], "lng": row[1], "heading_deg": row[2], "speed_mps": row[3],
            "event_time": row[4].isoformat(), "received_at": row[5].isoformat()}


async def get_position(session: AsyncSession, user: User, trip_id: uuid.UUID) -> dict | None:
    trip = await _participant_trip(session, user, trip_id)
    return await latest_position(session, trip.id)
