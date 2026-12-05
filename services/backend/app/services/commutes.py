"""Commute (recurring subscription) persistence and daily ride generation (Task-2.3/3.2).

Ride instances are generated idempotently: the unique (subscription, date, leg) constraint
plus ON CONFLICT DO NOTHING means repeated generation never duplicates a ride (DDR-0001).
"""

import uuid
from dataclasses import dataclass
from datetime import date, datetime, time, timedelta

from geoalchemy2 import WKTElement
from sqlalchemy import and_, func, select, update
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import DailyRideInstance, RecurringSubscription
from app.domain.commutes import recurrence as rec

MAX_RANGE_DAYS = 14
OPEN_STATES = ("scheduled", "confirmed", "skipped")


@dataclass
class CommuteView:
    sub: RecurringSubscription
    pickup: tuple[float, float]
    dropoff: tuple[float, float]


def point(lat: float, lng: float) -> WKTElement:
    return WKTElement(f"POINT({lng} {lat})", srid=4326)


def hhmm(t: time | None) -> str | None:
    return None if t is None else t.strftime("%H:%M")


def parse_hhmm(s: str | None) -> time | None:
    if s is None:
        return None
    h, m = s.split(":")
    return time(int(h), int(m))


def validate_route(pickup, dropoff, names: tuple[str, str] = ("pickup", "dropoff")) -> None:
    """Shared by commutes and driver availability: both ends in Lahore and far enough apart."""
    for name, p in zip(names, (pickup, dropoff), strict=True):
        if not rec.in_service_area(p.lat, p.lng):
            raise AppError(ErrorCode.OUTSIDE_SERVICE_AREA, "SmartRide currently serves Lahore only.",
                           {"field": name})
    if rec.distance_metres(pickup.lat, pickup.lng, dropoff.lat, dropoff.lng) < rec.MIN_TRIP_METRES:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Pickup and drop-off are too close together.",
                       {"fields": [{"field": names[1], "message": f"at least 300 m from {names[0]}"}]})


def _validate(body, today: date, keep_start: date | None = None) -> None:
    validate_route(body.pickup.point, body.dropoff.point)
    errors = []
    if len(set(body.weekdays)) != len(body.weekdays):
        errors.append({"field": "weekdays", "message": "duplicate day"})
    if body.return_time is not None and parse_hhmm(body.return_time) <= parse_hhmm(body.outbound_time):
        errors.append({"field": "return_time", "message": "must be after outbound_time"})
    if body.start_date < today and body.start_date != keep_start:
        errors.append({"field": "start_date", "message": "cannot be in the past"})
    if body.end_date is not None and body.end_date < body.start_date:
        errors.append({"field": "end_date", "message": "must be on or after start_date"})
    if errors:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Commute details are invalid.", {"fields": errors})


def _select_views():
    s = RecurringSubscription
    return select(s, func.ST_Y(s.pickup_geom), func.ST_X(s.pickup_geom),
                  func.ST_Y(s.dropoff_geom), func.ST_X(s.dropoff_geom))


def _view(row) -> CommuteView:
    return CommuteView(row[0], (row[1], row[2]), (row[3], row[4]))


async def list_commutes(session: AsyncSession, rider_id: uuid.UUID) -> list[CommuteView]:
    rows = await session.execute(_select_views().where(RecurringSubscription.rider_id == rider_id)
                                 .order_by(RecurringSubscription.created_at))
    return [_view(r) for r in rows.all()]


async def get_commute(session: AsyncSession, rider_id: uuid.UUID, commute_id: uuid.UUID) -> CommuteView:
    row = (await session.execute(_select_views().where(RecurringSubscription.id == commute_id,
                                                       RecurringSubscription.rider_id == rider_id))).first()
    if row is None:
        raise AppError(ErrorCode.NOT_FOUND, "Commute not found.")
    return _view(row)


async def _check_overlap(session, rider_id, body, mask, exclude: uuid.UUID | None) -> None:
    s = RecurringSubscription
    q = select(s.id).where(
        s.rider_id == rider_id, s.status == "active", s.days_mask.op("&")(mask) != 0,
        (s.end_date.is_(None)) | (s.end_date >= body.start_date),
    )
    if body.end_date is not None:
        q = q.where(s.start_date <= body.end_date)
    if exclude is not None:
        q = q.where(s.id != exclude)
    if (await session.execute(q.limit(1))).first():
        raise AppError(ErrorCode.CONFLICT, "You already have a commute on one of these days.")


def _apply(sub: RecurringSubscription, body, mask: int) -> None:
    sub.pickup_geom = point(body.pickup.point.lat, body.pickup.point.lng)
    sub.pickup_label = body.pickup.label
    sub.dropoff_geom = point(body.dropoff.point.lat, body.dropoff.point.lng)
    sub.dropoff_label = body.dropoff.label
    sub.days_mask = mask
    sub.outbound_time = parse_hhmm(body.outbound_time)
    sub.return_time = parse_hhmm(body.return_time)
    sub.start_date = body.start_date
    sub.end_date = body.end_date


async def create_commute(session: AsyncSession, rider_id: uuid.UUID, body, now: datetime) -> uuid.UUID:
    today = rec.local_today(now)
    _validate(body, today)
    mask = rec.mask_from_weekdays(body.weekdays)
    await _check_overlap(session, rider_id, body, mask, None)
    sub = RecurringSubscription(id=uuid.uuid4(), rider_id=rider_id, status="active")
    _apply(sub, body, mask)
    session.add(sub)
    await session.flush()
    await ensure_rides(session, rider_id, today, today + timedelta(days=1), now)
    return sub.id


async def _drop_unlocked_rides(session, commute_id: uuid.UUID, now: datetime, cancel: bool) -> None:
    r = DailyRideInstance
    cond = and_(r.subscription_id == commute_id, r.status.in_(OPEN_STATES), r.confirm_deadline > now)
    if cancel:
        await session.execute(update(r).where(cond).values(status="cancelled"))
    else:
        await session.execute(r.__table__.delete().where(cond))


async def replace_commute(session: AsyncSession, rider_id: uuid.UUID, commute_id: uuid.UUID, body,
                          now: datetime) -> None:
    view = await get_commute(session, rider_id, commute_id)
    if view.sub.status != "active":
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "Only an active commute can be changed.")
    today = rec.local_today(now)
    _validate(body, today, keep_start=view.sub.start_date)
    mask = rec.mask_from_weekdays(body.weekdays)
    await _check_overlap(session, rider_id, body, mask, commute_id)
    _apply(view.sub, body, mask)
    await _drop_unlocked_rides(session, commute_id, now, cancel=False)
    await session.flush()
    await ensure_rides(session, rider_id, today, today + timedelta(days=1), now)


async def cancel_commute(session: AsyncSession, rider_id: uuid.UUID, commute_id: uuid.UUID, now: datetime) -> None:
    view = await get_commute(session, rider_id, commute_id)
    if view.sub.status == "cancelled":
        return
    view.sub.status = "cancelled"
    await _drop_unlocked_rides(session, commute_id, now, cancel=True)
    await session.flush()


async def lock_due_rides(session: AsyncSession, now: datetime, rider_id: uuid.UUID | None = None,
                         service_date: date | None = None) -> int:
    """Silence means confirmed: scheduled rides past their 22:00 deadline become confirmed.

    Request paths pass a scope (the caller's rides, or the date being matched) so a request only touches what it
    is about; the nightly worker locks everything due.
    """
    r = DailyRideInstance
    q = update(r).where(r.status == "scheduled", r.confirm_deadline <= now)
    if rider_id is not None:
        q = q.where(r.rider_id == rider_id)
    if service_date is not None:
        q = q.where(r.service_date == service_date)
    res = await session.execute(q.values(status="confirmed"))
    return res.rowcount or 0


async def ensure_rides(session: AsyncSession, rider_id: uuid.UUID | None, frm: date, to: date,
                       now: datetime) -> None:
    """Create missing ride instances for active commutes in [frm, to], never for past dates."""
    frm = max(frm, rec.local_today(now))
    if to < frm:
        return
    s = RecurringSubscription
    q = select(s).where(s.status == "active", s.start_date <= to, (s.end_date.is_(None)) | (s.end_date >= frm))
    if rider_id is not None:
        q = q.where(s.rider_id == rider_id)
    rows = []
    for sub in (await session.execute(q)).scalars():
        for day in rec.service_dates(sub.days_mask, sub.start_date, sub.end_date, frm, to):
            legs = [("outbound", sub.outbound_time)] + ([("return", sub.return_time)] if sub.return_time else [])
            for leg, t in legs:
                locked = rec.is_locked(day, now)
                rows.append({"id": uuid.uuid4(), "subscription_id": sub.id, "rider_id": sub.rider_id,
                             "service_date": day, "leg": leg, "pickup_time": t,
                             "confirm_deadline": rec.confirm_deadline(day),
                             "status": "confirmed" if locked else "scheduled"})
    if rows:
        await session.execute(insert(DailyRideInstance).values(rows).on_conflict_do_nothing(
            constraint="uq_rides_subscription_date_leg"))


async def list_rides(session: AsyncSession, rider_id: uuid.UUID, frm: date | None, to: date | None,
                     now: datetime) -> list[DailyRideInstance]:
    today = rec.local_today(now)
    frm = frm or today
    to = to or today + timedelta(days=1)
    if to < frm or (to - frm).days > MAX_RANGE_DAYS:
        raise AppError(ErrorCode.VALIDATION_ERROR, f"Date range must be 0 to {MAX_RANGE_DAYS} days.")
    await lock_due_rides(session, now, rider_id=rider_id)
    await ensure_rides(session, rider_id, frm, to, now)
    r = DailyRideInstance
    q = select(r).where(r.rider_id == rider_id, r.service_date >= frm, r.service_date <= to) \
        .order_by(r.service_date, r.leg)
    return list((await session.execute(q)).scalars())


async def set_ride_choice(session: AsyncSession, rider_id: uuid.UUID, ride_id: uuid.UUID, choice: str,
                          now: datetime) -> DailyRideInstance:
    """Confirm or skip one ride before its 22:00 PKT deadline (Task-3.3).

    The row is locked FOR UPDATE so a concurrent lock job or matcher sees either the old or the new choice,
    never a half-applied one. Repeating the same choice is a no-op, which makes retries safe.
    """
    r = DailyRideInstance
    ride = (await session.execute(select(r).where(r.id == ride_id, r.rider_id == rider_id)
                                  .with_for_update())).scalar_one_or_none()
    if ride is None:
        raise AppError(ErrorCode.NOT_FOUND, "Ride not found.")
    if ride.status not in OPEN_STATES:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, f"This ride is already {ride.status}.",
                       {"status": ride.status})
    if now >= ride.confirm_deadline:
        if ride.status == "scheduled":
            ride.status = "confirmed"  # silence means confirmed
        raise AppError(ErrorCode.CONFIRMATION_LOCKED, "Changes closed at 22:00 the night before.",
                       {"status": ride.status, "confirm_deadline": ride.confirm_deadline.isoformat()})
    ride.status = choice
    await session.flush()
    return ride
