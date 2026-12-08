"""Dispatcher console (Task-4.8; FR13, UC13, ADR-0004 §2.3, DDR-0001 §2.3).

Alerts are `safety_events` (SOS and route anomalies). They move only forward NEW -> ACKNOWLEDGED -> INVESTIGATING
-> RESOLVED; resolving needs a note and tells the commuter (outbox). Every reveal of a phone number first writes a
`sensitive_access_log` row (append-only). Fleet = trips in progress with their latest position.
"""

import uuid
from datetime import datetime, timedelta

from sqlalchemy import func, select, text
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import (SafetyEvent, SensitiveAccessLog, StaffUser, Trip, TripLocation, TripMember, User)
from app.domain.auth import staff as staff_auth
from app.services import outbox
from app.services.trips import first_name

NEXT = {"NEW": "ACKNOWLEDGED", "ACKNOWLEDGED": "INVESTIGATING", "INVESTIGATING": "RESOLVED"}
REVEAL_ROLES = ("safety_officer", "super_admin")
MAX_FAILED, LOCK = 5, timedelta(minutes=15)
OPEN = ("NEW", "ACKNOWLEDGED", "INVESTIGATING")


def staff_view(s: StaffUser) -> dict:
    return {"id": str(s.id), "email": s.email, "display_name": s.display_name, "role": s.role}


async def login(session: AsyncSession, email: str, password: str, now: datetime) -> StaffUser:
    """Checks the password; 5 wrong tries lock the account for 15 minutes. One message for every failure."""
    s = (await session.execute(select(StaffUser).where(func.lower(StaffUser.email) == email.strip().lower())
                               .with_for_update())).scalar_one_or_none()
    wrong = AppError(ErrorCode.UNAUTHENTICATED, "Email or password is not correct, or the account is locked.")
    if s is None or not s.is_active:
        staff_auth.verify_password(password, staff_auth.hash_password("timing-equaliser"))  # same cost either way
        raise wrong
    if s.locked_until and s.locked_until > now:
        raise wrong
    if not staff_auth.verify_password(password, s.password_hash):
        s.failed_logins += 1
        if s.failed_logins >= MAX_FAILED:
            s.locked_until, s.failed_logins = now + LOCK, 0
        await session.commit()
        raise wrong
    s.failed_logins, s.locked_until = 0, None
    await session.commit()
    return s


def _alert_view(e: SafetyEvent, lat, lng, reporter: User | None, trip: Trip | None, now: datetime) -> dict:
    ev = e.evidence or {}
    escalated = "escalated_at" in ev or (e.type == "SOS" and e.status == "NEW"
                                         and e.created_at <= now - timedelta(seconds=30))
    return {
        "id": str(e.id), "type": e.type, "status": e.status, "created_at": e.created_at.isoformat(),
        "event_time": e.event_time.isoformat() if e.event_time else None,
        "location": {"lat": lat, "lng": lng} if lat is not None else None,
        "reporter": first_name(reporter) if reporter else None, "trip_id": str(e.trip_id) if e.trip_id else None,
        "trip_status": trip.status if trip else None, "escalated": escalated,
        "summary": ev.get("rule") or ("SOS raised by the rider" if e.type == "SOS" else e.type),
        "history": ev.get("history", []), "can_reveal_phone": bool(reporter and reporter.phone_e164),
    }


async def list_alerts(session: AsyncSession, status: str | None, now: datetime, limit: int = 500) -> list[dict]:
    s = SafetyEvent
    q = select(s, func.ST_Y(s.location), func.ST_X(s.location), User, Trip).outerjoin(
        User, User.id == s.reporter_id).outerjoin(Trip, Trip.id == s.trip_id)
    q = q.where(s.status == status) if status else q.where(s.status.in_(OPEN))
    rows = (await session.execute(q.order_by(s.created_at.desc()).limit(limit))).all()
    out = [_alert_view(e, lat, lng, u, t, now) for e, lat, lng, u, t in rows]
    # Escalated SOS first (TC-12 step 5), then newest.
    return sorted(out, key=lambda a: (not a["escalated"], a["status"] != "NEW"))


async def _load(session: AsyncSession, alert_id: uuid.UUID, lock: bool = False) -> SafetyEvent:
    q = select(SafetyEvent).where(SafetyEvent.id == alert_id)
    e = (await session.execute(q.with_for_update() if lock else q)).scalar_one_or_none()
    if e is None:
        raise AppError(ErrorCode.NOT_FOUND, "Alert not found.")
    return e


async def transition(session: AsyncSession, actor: StaffUser, alert_id: uuid.UUID, to: str, note: str | None,
                     now: datetime) -> dict:
    e = await _load(session, alert_id, lock=True)
    if NEXT.get(e.status) != to:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, f"An alert in {e.status} cannot move to {to}.")
    if to == "RESOLVED" and not (note and note.strip()):
        raise AppError(ErrorCode.VALIDATION_ERROR, "Write a short note to resolve the alert.")
    ev = dict(e.evidence or {})
    ev["history"] = [*ev.get("history", []), {"from": e.status, "to": to, "by": actor.display_name,
                                              "by_id": str(actor.id), "at": now.isoformat(),
                                              "note": (note or "").strip() or None}]
    e.status, e.evidence = to, ev
    if to == "RESOLVED":
        await _tell_commuters(session, e, now)
    await session.commit()
    return await alert(session, alert_id, now)


async def _tell_commuters(session: AsyncSession, e: SafetyEvent, now: datetime) -> None:
    """UC13 postcondition: the commuter is told the alert was reviewed (sent after commit, Task-2.7)."""
    people = {e.reporter_id} if e.reporter_id else set()
    if e.type != "SOS" and e.trip_id:
        people |= set((await session.execute(select(TripMember.rider_id).where(
            TripMember.trip_id == e.trip_id, TripMember.status != "removed"))).scalars())
    for uid in people:
        await outbox.enqueue(session, uid, "safety_alert", "Your safety alert was reviewed",
                             "SmartRide's safety team reviewed your alert and closed it. If you still need help, "
                             "hold SOS or call 15.", f"resolved:{e.id}:{uid}", {"event_id": str(e.id)},
                             now + timedelta(hours=12))


async def alert(session: AsyncSession, alert_id: uuid.UUID, now: datetime) -> dict:
    s = SafetyEvent
    row = (await session.execute(select(s, func.ST_Y(s.location), func.ST_X(s.location), User, Trip).outerjoin(
        User, User.id == s.reporter_id).outerjoin(Trip, Trip.id == s.trip_id).where(s.id == alert_id))).first()
    if row is None:
        raise AppError(ErrorCode.NOT_FOUND, "Alert not found.")
    return _alert_view(*row, now)


async def reveal_phone(session: AsyncSession, actor: StaffUser, alert_id: uuid.UUID, reason: str) -> dict:
    """FR13-03: audit first, then reveal. Safety officers and super admins only."""
    if actor.role not in REVEAL_ROLES:
        raise AppError(ErrorCode.FORBIDDEN, "Your role cannot reveal phone numbers. Ask a safety officer.")
    if not reason.strip():
        raise AppError(ErrorCode.VALIDATION_ERROR, "Give a reason for revealing the phone number.")
    e = await _load(session, alert_id)
    reporter = await session.get(User, e.reporter_id) if e.reporter_id else None
    if reporter is None or not reporter.phone_e164:
        raise AppError(ErrorCode.NOT_FOUND, "There is no phone number to reveal for this alert.")
    session.add(SensitiveAccessLog(id=uuid.uuid4(), actor_id=actor.id, target_user_id=reporter.id,
                                   resource_type="PHONE_NUMBER", access_reason=reason.strip()[:255],
                                   safety_event_id=e.id))
    await session.commit()  # the audit row is durable before the number leaves the server
    return {"phone_e164": reporter.phone_e164, "name": first_name(reporter)}


async def fleet(session: AsyncSession) -> list[dict]:
    """Trips in progress with their latest position, for the live map (polled; ADR-0010)."""
    loc = TripLocation
    latest = (select(loc.trip_id, func.max(loc.event_time).label("t")).group_by(loc.trip_id).subquery())
    rows = (await session.execute(
        select(Trip, User, func.ST_Y(loc.location), func.ST_X(loc.location), loc.event_time, loc.speed_mps)
        .join(User, User.id == Trip.driver_id)
        .outerjoin(latest, latest.c.trip_id == Trip.id)
        .outerjoin(loc, (loc.trip_id == Trip.id) & (loc.event_time == latest.c.t))
        .where(Trip.status == "in_progress").order_by(Trip.started_at))).all()
    open_alerts = dict((await session.execute(text(
        "SELECT trip_id, count(*) FROM safety_events WHERE status IN ('NEW','ACKNOWLEDGED','INVESTIGATING') "
        "AND trip_id IS NOT NULL GROUP BY trip_id"))).all())
    seen, out = set(), []
    for trip, driver, lat, lng, at, speed in rows:
        if trip.id in seen:
            continue
        seen.add(trip.id)
        onboard = (await session.execute(select(func.count()).where(
            TripMember.trip_id == trip.id, TripMember.status == "onboard"))).scalar_one()
        out.append({"trip_id": str(trip.id), "leg": trip.leg, "driver": first_name(driver),
                    "riders": trip.active_seats, "onboard": onboard, "open_alerts": open_alerts.get(trip.id, 0),
                    "position": {"lat": lat, "lng": lng, "at": at.isoformat(), "speed_mps": speed}
                    if lat is not None else None})
    return out
