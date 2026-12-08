"""Read model for matched trips (Task-3.10 results; trip state changes come in Task-3.11).

Privacy (ADR-0006): a rider sees the driver's first name and vehicle, their own entry and only a count of
co-riders. A driver sees each rider's first name, pickup, drop-off and order. Phone numbers are never returned.
"""

import uuid
from datetime import date

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import (DailyRideInstance, RecurringSubscription, Trip, TripMember, TripReassignment, User,
                           Vehicle)
from app.services.commutes import hhmm


def first_name(u: User | None) -> str:
    return ((u.display_name or "").split() or ["SmartRide user"])[0] if u else "SmartRide user"


def _place(lat, lng, label):
    return {"point": {"lat": lat, "lng": lng}, "label": label}


async def _members(session: AsyncSession, trip_id: uuid.UUID, leg: str) -> list[dict]:
    m, r, s = TripMember, DailyRideInstance, RecurringSubscription
    rows = (await session.execute(
        select(m, User, func.ST_Y(s.pickup_geom), func.ST_X(s.pickup_geom), s.pickup_label,
               func.ST_Y(s.dropoff_geom), func.ST_X(s.dropoff_geom), s.dropoff_label)
        .join(r, r.id == m.ride_instance_id).join(s, s.id == r.subscription_id).join(User, User.id == m.rider_id)
        .where(m.trip_id == trip_id, m.status != "removed").order_by(m.pickup_order))).all()
    out = []
    for row in rows:
        home, away = _place(row[2], row[3], row[4]), _place(row[5], row[6], row[7])
        pickup, dropoff = (away, home) if leg == "return" else (home, away)  # return leg runs backwards
        out.append({"id": str(row[0].id), "rider_id": row[0].rider_id, "first_name": first_name(row[1]),
             "pickup": pickup, "dropoff": dropoff,
             "order": row[0].pickup_order, "planned_pickup_time": hhmm(row[0].planned_pickup_time),
             "status": row[0].status})
    return out


async def trip_view(session: AsyncSession, trip: Trip, viewer_id: uuid.UUID) -> dict:
    driver = await session.get(User, trip.driver_id)
    vehicle = await session.get(Vehicle, trip.vehicle_id)
    members = await _members(session, trip.id, trip.leg)
    is_driver = trip.driver_id == viewer_id
    mine = members if is_driver else [x for x in members if x["rider_id"] == viewer_id]
    if not is_driver and not mine:
        raise AppError(ErrorCode.FORBIDDEN, "You are not on this trip.")
    for x in mine:
        x.pop("rider_id")
    # FR08: the driver is being asked "on your way?" while an escalation for this trip is open
    route_check = is_driver and trip.status == "planned" and (await session.execute(
        select(func.count()).select_from(TripReassignment).where(
            TripReassignment.trip_id == trip.id, TripReassignment.primary_driver_id == viewer_id,
            TripReassignment.state.in_(("primary_alerted", "backups_queried", "surge"))))).scalar_one() > 0
    return {
        "id": str(trip.id), "service_date": trip.service_date.isoformat(), "leg": trip.leg, "status": trip.status,
        "driver": {"first_name": first_name(driver),
                   "vehicle": {"make_model": vehicle.make_model, "colour": vehicle.colour, "plate": vehicle.plate,
                               "seats": vehicle.seats}},
        "members": mine,
        "co_rider_count": 0 if is_driver else len(members) - 1,
        "started_at": trip.started_at.isoformat() if trip.started_at else None,
        "completed_at": trip.completed_at.isoformat() if trip.completed_at else None,
        "route_check": route_check,
    }


async def list_trips(session: AsyncSession, user: User, on: date | None, today: date) -> list[dict]:
    q = select(Trip).where(Trip.status != "cancelled")
    if user.active_role == "driver":
        q = q.where(Trip.driver_id == user.id)
    else:
        q = q.where(Trip.id.in_(select(TripMember.trip_id).where(TripMember.rider_id == user.id,
                                                                 TripMember.status != "removed")))
    q = q.where(Trip.service_date == on) if on else q.where(Trip.service_date >= today)
    trips = (await session.execute(q.order_by(Trip.service_date, Trip.leg).limit(20))).scalars().all()
    return [await trip_view(session, t, user.id) for t in trips]


async def get_trip(session: AsyncSession, user: User, trip_id: uuid.UUID) -> dict:
    trip = await session.get(Trip, trip_id)
    if trip is None:
        raise AppError(ErrorCode.NOT_FOUND, "Trip not found.")
    return await trip_view(session, trip, user.id)
