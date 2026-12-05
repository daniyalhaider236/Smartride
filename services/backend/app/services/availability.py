"""Driver weekly availability: where from, where to, which days, time windows and seats (Task-3.9, ADR-0006)."""

import uuid
from dataclasses import dataclass

from sqlalchemy import func, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import DriverAvailability, DriverProfile
from app.domain.commutes import recurrence as rec
from app.services import accounts
from app.services.commutes import parse_hhmm, point, validate_route


@dataclass
class AvailabilityView:
    row: DriverAvailability
    origin: tuple[float, float]
    destination: tuple[float, float]


async def _require_driver(session: AsyncSession, user_id: uuid.UUID):
    vehicle = await accounts.active_vehicle(session, user_id)
    if await session.get(DriverProfile, user_id) is None or vehicle is None:
        raise AppError(ErrorCode.DRIVER_PROFILE_REQUIRED, "Add your vehicle before setting availability.")
    return vehicle


def _validate(body, vehicle_seats: int) -> None:
    validate_route(body.origin.point, body.destination.point, ("origin", "destination"))
    errors = []
    if len(set(body.weekdays)) != len(body.weekdays):
        errors.append({"field": "weekdays", "message": "duplicate day"})
    ob = body.outbound_window
    if parse_hhmm(ob.start) >= parse_hhmm(ob.end):
        errors.append({"field": "outbound_window", "message": "start must be before end"})
    rw = body.return_window
    if rw is not None:
        if parse_hhmm(rw.start) >= parse_hhmm(rw.end):
            errors.append({"field": "return_window", "message": "start must be before end"})
        elif parse_hhmm(rw.start) < parse_hhmm(ob.end):
            errors.append({"field": "return_window", "message": "must start after the outbound window ends"})
    if body.seats > vehicle_seats:
        errors.append({"field": "seats", "message": f"your vehicle offers {vehicle_seats} seats"})
    if errors:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Availability details are invalid.", {"fields": errors})


async def get_availability(session: AsyncSession, driver_id: uuid.UUID) -> AvailabilityView:
    await _require_driver(session, driver_id)
    a = DriverAvailability
    row = (await session.execute(select(a, func.ST_Y(a.origin_geom), func.ST_X(a.origin_geom),
                                        func.ST_Y(a.destination_geom), func.ST_X(a.destination_geom))
                                 .where(a.driver_id == driver_id))).first()
    if row is None:
        raise AppError(ErrorCode.NOT_FOUND, "No availability set yet.")
    return AvailabilityView(row[0], (row[1], row[2]), (row[3], row[4]))


async def set_availability(session: AsyncSession, driver_id: uuid.UUID, body) -> AvailabilityView:
    vehicle = await _require_driver(session, driver_id)
    _validate(body, vehicle.seats)
    rw = body.return_window
    values = {
        "origin_geom": point(body.origin.point.lat, body.origin.point.lng), "origin_label": body.origin.label,
        "destination_geom": point(body.destination.point.lat, body.destination.point.lng),
        "destination_label": body.destination.label,
        "days_mask": rec.mask_from_weekdays(body.weekdays),
        "outbound_start": parse_hhmm(body.outbound_window.start),
        "outbound_end": parse_hhmm(body.outbound_window.end),
        "return_start": parse_hhmm(rw.start) if rw else None, "return_end": parse_hhmm(rw.end) if rw else None,
        "seats": body.seats, "is_active": body.is_active, "updated_at": func.now(),
    }
    stmt = insert(DriverAvailability).values(id=uuid.uuid4(), driver_id=driver_id, **values)
    await session.execute(stmt.on_conflict_do_update(index_elements=["driver_id"], set_=values))
    session.expire_all()
    return await get_availability(session, driver_id)
