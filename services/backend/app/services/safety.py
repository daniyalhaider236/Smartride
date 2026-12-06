"""SOS alert, save only (Phase F3 / Task-4.7 prototype slice, ADR-0006: "save SOS alert" if time remains).

Persist-before-fanout (ADR-0002): the alert is committed to `safety_events` first. Delivery to contacts or an
operator is deferred by ADR-0006, so nothing is sent yet; `notified` is always false in the prototype.
A retry with the same client_event_id returns the saved alert instead of creating a second one.
"""

import uuid
from datetime import datetime

from sqlalchemy import func, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.models import SafetyEvent, User
from app.services.tracking import _participant_trip


def _view(e: SafetyEvent, lat, lng) -> dict:
    return {"id": str(e.id), "type": e.type, "status": e.status,
            "trip_id": str(e.trip_id) if e.trip_id else None,
            "location": {"lat": lat, "lng": lng} if lat is not None else None,
            "event_time": e.event_time.isoformat() if e.event_time else None,
            "created_at": e.created_at.isoformat(), "notified": False}


async def _load(session: AsyncSession, user: User, client_event_id: str):
    s = SafetyEvent
    return (await session.execute(select(s, func.ST_Y(s.location), func.ST_X(s.location)).where(
        s.reporter_id == user.id, s.client_event_id == client_event_id))).first()


async def save_sos(session: AsyncSession, user: User, client_event_id: str, trip_id: uuid.UUID | None,
                   lat: float | None, lng: float | None, event_time: datetime | None) -> tuple[dict, bool]:
    """Returns (alert, created). Only the trip's driver or riders may attach a trip."""
    if trip_id is not None:
        await _participant_trip(session, user, trip_id)
    values = {"id": uuid.uuid4(), "type": "SOS", "reporter_id": user.id, "trip_id": trip_id,
              "client_event_id": client_event_id, "event_time": event_time, "status": "NEW",
              "location": f"SRID=4326;POINT({lng} {lat})" if lat is not None and lng is not None else None}
    created = (await session.execute(insert(SafetyEvent).values(values)
                                     .on_conflict_do_nothing(constraint="uq_safety_client_event")
                                     .returning(SafetyEvent.id))).first() is not None
    await session.commit()  # persisted before anything else happens
    row = await _load(session, user, client_event_id)
    return _view(*row), created
