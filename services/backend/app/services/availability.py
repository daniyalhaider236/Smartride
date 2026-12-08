"""Driver weekly availability: where from, where to, which days, time windows and seats (Task-3.9, ADR-0006)."""

import uuid
from dataclasses import dataclass
from datetime import time

from sqlalchemy import func, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import AvailabilityDayWindow, DriverAvailability, DriverProfile
from app.domain.commutes import recurrence as rec
from app.services import accounts
from app.services.commutes import parse_hhmm, point, validate_route


# weekday (0 = Monday) -> (outbound start, outbound end, return start or None, return end or None)
DayWindows = dict[int, tuple[time, time, time | None, time | None]]


@dataclass
class AvailabilityView:
    row: DriverAvailability
    origin: tuple[float, float]
    destination: tuple[float, float]
    days: DayWindows  # effective windows for every driving day (Task-3.12)


async def _require_driver(session: AsyncSession, user_id: uuid.UUID):
    vehicle = await accounts.active_vehicle(session, user_id)
    if await session.get(DriverProfile, user_id) is None or vehicle is None:
        raise AppError(ErrorCode.DRIVER_PROFILE_REQUIRED, "Add your vehicle before setting availability.")
    return vehicle


def _windows(ob, rw, errors: list, label: str = ""):
    """Check one day's windows; `label` prefixes messages for a per-day schedule entry."""
    field = "schedule" if label else None
    if parse_hhmm(ob.start) >= parse_hhmm(ob.end):
        errors.append({"field": field or "outbound_window", "message": f"{label}outbound start must be before end"})
    if rw is not None:
        if parse_hhmm(rw.start) >= parse_hhmm(rw.end):
            errors.append({"field": field or "return_window", "message": f"{label}return start must be before end"})
        elif parse_hhmm(rw.start) < parse_hhmm(ob.end):
            errors.append({"field": field or "return_window",
                           "message": f"{label}return window must start after the outbound window ends"})
    return (parse_hhmm(ob.start), parse_hhmm(ob.end),
            parse_hhmm(rw.start) if rw else None, parse_hhmm(rw.end) if rw else None)


def _days(body, errors: list) -> DayWindows:
    """The driving days and windows: one `schedule` entry per day (Task-3.12), or the same windows every weekday."""
    if body.schedule is not None:
        if body.weekdays is not None or body.outbound_window is not None or body.return_window is not None:
            errors.append({"field": "schedule", "message": "send either schedule or weekdays and windows, not both"})
        days: DayWindows = {}
        for d in body.schedule:
            i = rec.WEEKDAYS.index(d.day)
            if i in days:
                errors.append({"field": "schedule", "message": f"{d.day} appears twice"})
                continue
            days[i] = _windows(d.outbound_window, d.return_window, errors, f"{d.day}: ")
        return days
    if body.weekdays is None or body.outbound_window is None:
        errors.append({"field": "weekdays",
                       "message": "weekdays and outbound_window are required without a schedule"})
        return {}
    if len(set(body.weekdays)) != len(body.weekdays):
        errors.append({"field": "weekdays", "message": "duplicate day"})
    w = _windows(body.outbound_window, body.return_window, errors)
    return {rec.WEEKDAYS.index(d): w for d in body.weekdays}


def _validate(body, vehicle_seats: int) -> DayWindows:
    validate_route(body.origin.point, body.destination.point, ("origin", "destination"))
    errors = []
    days = _days(body, errors)
    if body.seats > vehicle_seats:
        errors.append({"field": "seats", "message": f"your vehicle offers {vehicle_seats} seats"})
    if errors:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Availability details are invalid.", {"fields": errors})
    return days


async def get_availability(session: AsyncSession, driver_id: uuid.UUID) -> AvailabilityView:
    await _require_driver(session, driver_id)
    a = DriverAvailability
    row = (await session.execute(select(a, func.ST_Y(a.origin_geom), func.ST_X(a.origin_geom),
                                        func.ST_Y(a.destination_geom), func.ST_X(a.destination_geom))
                                 .where(a.driver_id == driver_id))).first()
    if row is None:
        raise AppError(ErrorCode.NOT_FOUND, "No availability set yet.")
    a = row[0]
    w = AvailabilityDayWindow
    stored = {x.weekday: (x.outbound_start, x.outbound_end, x.return_start, x.return_end) for x in
              (await session.execute(select(w).where(w.availability_id == a.id))).scalars()}
    days = dict(sorted(stored.items())) or {
        i: (a.outbound_start, a.outbound_end, a.return_start, a.return_end)
        for i in range(7) if a.days_mask & (1 << i)}
    return AvailabilityView(a, (row[1], row[2]), (row[3], row[4]), days)


async def set_availability(session: AsyncSession, driver_id: uuid.UUID, body) -> AvailabilityView:
    vehicle = await _require_driver(session, driver_id)
    days = _validate(body, vehicle.seats)
    # The first driving day's windows; with a per-day schedule the rows in availability_day_windows decide each day.
    ob_start, ob_end, rt_start, rt_end = days[min(days)]
    values = {
        "origin_geom": point(body.origin.point.lat, body.origin.point.lng), "origin_label": body.origin.label,
        "destination_geom": point(body.destination.point.lat, body.destination.point.lng),
        "destination_label": body.destination.label,
        "days_mask": sum(1 << i for i in days),
        "outbound_start": ob_start, "outbound_end": ob_end, "return_start": rt_start, "return_end": rt_end,
        "seats": body.seats, "is_active": body.is_active, "updated_at": func.now(),
    }
    stmt = insert(DriverAvailability).values(id=uuid.uuid4(), driver_id=driver_id, **values)
    availability_id = (await session.execute(
        stmt.on_conflict_do_update(index_elements=["driver_id"], set_=values).returning(DriverAvailability.id)
    )).scalar_one()
    w = AvailabilityDayWindow
    await session.execute(w.__table__.delete().where(w.availability_id == availability_id))
    if body.schedule is not None:
        await session.execute(insert(w).values([
            {"availability_id": availability_id, "weekday": i, "outbound_start": v[0], "outbound_end": v[1],
             "return_start": v[2], "return_end": v[3]} for i, v in days.items()]))
    session.expire_all()
    return await get_availability(session, driver_id)
