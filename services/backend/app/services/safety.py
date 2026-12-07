"""SOS, dual vector (Task-4.7 save + Task-3.5 fanout; FR12, UC12, ADR-0003 §2.3).

Vector 1: the alert is saved in `safety_events` and, in the same transaction, the fanout to emergency contacts is
queued in the outbox (push to contacts with an account, SMS to all); it is sent only after commit (ADR-0002 §2.3).
The phone's own SMS (Vector 2) does not depend on any of this. A retry with the same client_event_id returns the
saved alert instead of creating a second one. Not reported safe within 30 s -> escalated.
"""

import uuid
from datetime import datetime, timedelta

from sqlalchemy import func, select, text, update
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.envelope import AppError, ErrorCode
from app.db.models import Outbox, SafetyEvent, Trip, TripLocation, User
from app.services import outbox
from app.services.trips import first_name
from app.services.tracking import _participant_trip


ESCALATE_AFTER = timedelta(seconds=30)  # FR12-03 "I am safe" countdown
TRACKING_TTL = timedelta(hours=24)


def tracking_link(alert_id: str) -> str:
    return f"{get_settings().public_base_url.rstrip('/')}/t/{alert_id}"


def _view(e: SafetyEvent, lat, lng) -> dict:
    ev = e.evidence or {}
    return {"id": str(e.id), "type": e.type, "status": e.status,
            "trip_id": str(e.trip_id) if e.trip_id else None,
            "location": {"lat": lat, "lng": lng} if lat is not None else None,
            "event_time": e.event_time.isoformat() if e.event_time else None,
            "created_at": e.created_at.isoformat(), "notified": bool(ev.get("contacts_notified")),
            "escalated": "escalated_at" in ev, "tracking_url": tracking_link(e.client_event_id or str(e.id))}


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
    row = (await session.execute(insert(SafetyEvent).values(values)
                                 .on_conflict_do_nothing(constraint="uq_safety_client_event")
                                 .returning(SafetyEvent.id, SafetyEvent.created_at))).first()
    created = row is not None
    if created:
        # Vector 1 fanout, queued in this same transaction; sent only after the commit below.
        n = await outbox.sos_fanout(session, user, row[0], client_event_id, tracking_link(client_event_id), row[1])
        await session.execute(update(SafetyEvent).where(SafetyEvent.id == row[0])
                              .values(evidence={"contacts_notified": n, "vector": "server"}))
    await session.commit()  # persisted before anything else happens
    row = await _load(session, user, client_event_id)
    return _view(*row), created


async def mark_safe(session: AsyncSession, user: User, client_event_id: str, now: datetime) -> dict:
    """The reporter says they are safe: resolve the alert and stop texts that have not gone out yet."""
    row = await _load(session, user, client_event_id)
    if row is None:
        raise AppError(ErrorCode.NOT_FOUND, "SOS alert not found.")
    e = row[0]
    if e.status != "RESOLVED":
        e.status = "RESOLVED"
        e.evidence = {**(e.evidence or {}), "resolution": "reporter_safe", "resolved_at": now.isoformat()}
        await session.execute(update(Outbox).where(
            Outbox.status == "pending", Outbox.kind.in_(("sos_alert", "sos_sms")),
            Outbox.dedup_key.like(f"sos:{e.id}:%")).values(status="expired", last_error="reporter safe"))
    await session.commit()
    row = await _load(session, user, client_event_id)
    return _view(*row)


async def escalate_due(session: AsyncSession, now: datetime, only_reporters: list | None = None) -> int:
    """Every SOS still NEW 30 s after it was saved is escalated (TC-12 step 5). Server-side, so it holds when the
    phone is offline or taken. The dispatcher console (Task-4.8) lists escalated alerts first."""
    res = await session.execute(text(
        "UPDATE safety_events SET evidence = coalesce(evidence, '{}'::jsonb) || jsonb_build_object('escalated_at', "
        "CAST(:now AS text)) WHERE type = 'SOS' AND status = 'NEW' AND created_at <= :cutoff "
        "AND NOT coalesce(evidence, '{}'::jsonb) ? 'escalated_at'"
        + (" AND reporter_id = ANY(:only)" if only_reporters is not None else "")),
        {"now": now.isoformat(), "cutoff": now - ESCALATE_AFTER,
         **({"only": list(only_reporters)} if only_reporters is not None else {})})
    await session.commit()
    return res.rowcount or 0


async def tracking_view(session: AsyncSession, alert_id: str, now: datetime) -> dict:
    """Public live view behind the SOS link: who, where the SOS was raised, where the car is now. 24 h only."""
    s = SafetyEvent
    row = (await session.execute(select(s, func.ST_Y(s.location), func.ST_X(s.location)).where(
        s.type == "SOS", s.client_event_id == alert_id).order_by(s.created_at.desc()).limit(1))).first()
    if row is None or row[0].created_at < now - TRACKING_TTL:
        raise AppError(ErrorCode.NOT_FOUND, "This SOS link is not active.")
    e, lat, lng = row
    reporter = await session.get(User, e.reporter_id) if e.reporter_id else None
    position = None
    if e.trip_id:
        loc = TripLocation
        p = (await session.execute(select(func.ST_Y(loc.location), func.ST_X(loc.location), loc.event_time).where(
            loc.trip_id == e.trip_id).order_by(loc.event_time.desc()).limit(1))).first()
        trip = await session.get(Trip, e.trip_id)
        if p is not None:
            position = {"lat": p[0], "lng": p[1], "at": p[2].isoformat(),
                        "trip_status": trip.status if trip else None}
    ev = e.evidence or {}
    return {"name": first_name(reporter) or "SmartRide rider", "status": e.status,
            "safe": ev.get("resolution") == "reporter_safe", "escalated": "escalated_at" in ev,
            "raised_at": e.created_at.isoformat(),
            "sos_location": {"lat": lat, "lng": lng} if lat is not None else None, "vehicle": position}
