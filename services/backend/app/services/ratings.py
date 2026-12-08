"""Two-way ride ratings (Task-5.9; documentation FR14-01, UC14, TC-14 steps 1-2).

After a completed trip the rider rates the driver and the driver rates each rider who was dropped off, within
RATE_WITHIN_DAYS of the ride. Each rating attaches to the rated ride instance; the ratee and the direction are
derived from the trip, never taken from the client. One rating per party per ride (unique ride-rater constraint,
UC14 exception). Skipping is allowed: nothing waits on a rating (UC14 alternative flow).
"""

import uuid
from datetime import datetime, timedelta

from sqlalchemy import and_, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import DailyRideInstance, Rating, Trip, TripMember, User
from app.domain.commutes.recurrence import local_today
from app.domain.scoring import ratings as rr
from app.services.commutes import hhmm
from app.services.trips import first_name


def _view(r: Rating) -> dict:
    return {"id": str(r.id), "ride_id": str(r.ride_id), "rater_role": r.rater_role, "stars": r.stars,
            "tags": list(r.tags), "created_at": r.created_at.isoformat()}


def _tags(role: str) -> list[dict]:
    return [{"key": k, "label": v} for k, v in rr.allowed_tags(role).items()]


async def pending(session: AsyncSession, user: User, now: datetime) -> list[dict]:
    """Completed rides of the last week the caller has not rated yet, for their active role."""
    since = local_today(now) - timedelta(days=rr.RATE_WITHIN_DAYS)
    m, t, r = TripMember, Trip, DailyRideInstance
    driver = user.active_role == "driver"
    other = User.id == (m.rider_id if driver else t.driver_id)
    mine = t.driver_id == user.id if driver else m.rider_id == user.id
    rated = select(Rating.id).where(Rating.ride_id == m.ride_instance_id, Rating.rater_id == user.id).exists()
    rows = (await session.execute(
        select(m, t, r, User).join(t, t.id == m.trip_id).join(r, r.id == m.ride_instance_id).join(User, other)
        .where(mine, t.status == "completed", m.status == "dropped_off", t.service_date >= since, ~rated)
        .order_by(t.service_date.desc(), t.leg, m.pickup_order).limit(20))).all()
    role = "driver" if driver else "rider"
    return [{"ride_id": str(row[2].id), "trip_id": str(row[1].id), "rater_role": role, "with": first_name(row[3]),
             "service_date": row[1].service_date.isoformat(), "leg": row[1].leg,
             "pickup_time": hhmm(row[0].planned_pickup_time) or hhmm(row[2].pickup_time), "tags": _tags(role)}
            for row in rows]


async def submit(session: AsyncSession, user: User, ride_id: uuid.UUID, stars: int, tags: list[str],
                 now: datetime) -> dict:
    row = (await session.execute(
        select(TripMember, Trip).join(Trip, Trip.id == TripMember.trip_id)
        .where(and_(TripMember.ride_instance_id == ride_id, TripMember.status != "removed")))).first()
    if row is None:
        raise AppError(ErrorCode.NOT_FOUND, "Ride not found.")
    member, trip = row
    if member.rider_id == user.id:
        role, ratee = "rider", trip.driver_id
    elif trip.driver_id == user.id:
        role, ratee = "driver", member.rider_id
    else:
        raise AppError(ErrorCode.NOT_FOUND, "Ride not found.")
    if trip.status != "completed" or member.status != "dropped_off":
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "You can rate a ride once it is completed.")
    if trip.service_date < local_today(now) - timedelta(days=rr.RATE_WITHIN_DAYS):
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, f"Ratings close {rr.RATE_WITHIN_DAYS} days after the ride.")
    allowed = rr.allowed_tags(role)
    unknown = sorted(set(tags) - set(allowed))
    if unknown:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Unknown tag.", {"tags": unknown, "allowed": sorted(allowed)})
    rating = Rating(id=uuid.uuid4(), ride_id=ride_id, trip_id=trip.id, rater_id=user.id, ratee_id=ratee,
                    rater_role=role, stars=stars, tags=[t for t in allowed if t in set(tags)], created_at=now)
    try:
        async with session.begin_nested():
            session.add(rating)
    except IntegrityError:
        raise AppError(ErrorCode.CONFLICT, "You have already rated this ride.") from None
    return _view(rating)
