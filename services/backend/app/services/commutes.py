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
from app.db.models import CommuteDayTime, DailyRideInstance, RecurringSubscription
from app.domain.commutes import recurrence as rec

MAX_RANGE_DAYS = 14
# weekday (0 = Monday) -> (outbound pickup, return pickup or None)
DayTimes = dict[int, tuple[time, time | None]]
OPEN_STATES = ("scheduled", "confirmed", "skipped")


@dataclass
class CommuteView:
    sub: RecurringSubscription
    pickup: tuple[float, float]
    dropoff: tuple[float, float]
    days: DayTimes  # effective times for every commute day (Task-3.12)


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


def _days(body, errors: list) -> DayTimes:
    """The commute's days and times: one `schedule` entry per day (Task-3.12), or the same times every weekday."""
    if body.schedule is not None:
        if body.weekdays is not None or body.outbound_time is not None or body.return_time is not None:
            errors.append({"field": "schedule", "message": "send either schedule or weekdays and times, not both"})
        days: DayTimes = {}
        for d in body.schedule:
            i = rec.WEEKDAYS.index(d.day)
            if i in days:
                errors.append({"field": "schedule", "message": f"{d.day} appears twice"})
                continue
            out, ret = parse_hhmm(d.outbound_time), parse_hhmm(d.return_time)
            if ret is not None and ret <= out:
                errors.append({"field": "schedule", "message": f"{d.day}: return_time must be after outbound_time"})
            days[i] = (out, ret)
        return days
    if body.weekdays is None or body.outbound_time is None:
        errors.append({"field": "weekdays", "message": "weekdays and outbound_time are required without a schedule"})
        return {}
    if len(set(body.weekdays)) != len(body.weekdays):
        errors.append({"field": "weekdays", "message": "duplicate day"})
    out, ret = parse_hhmm(body.outbound_time), parse_hhmm(body.return_time)
    if ret is not None and ret <= out:
        errors.append({"field": "return_time", "message": "must be after outbound_time"})
    return {rec.WEEKDAYS.index(d): (out, ret) for d in body.weekdays}


def _validate(body, today: date, keep_start: date | None = None) -> DayTimes:
    validate_route(body.pickup.point, body.dropoff.point)
    errors = []
    days = _days(body, errors)
    if body.start_date < today and body.start_date != keep_start:
        errors.append({"field": "start_date", "message": "cannot be in the past"})
    if body.end_date is not None and body.end_date < body.start_date:
        errors.append({"field": "end_date", "message": "must be on or after start_date"})
    if errors:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Commute details are invalid.", {"fields": errors})
    return days


def _mask(days: DayTimes) -> int:
    return sum(1 << i for i in days)


async def day_rows(session: AsyncSession, sub_ids) -> dict[uuid.UUID, DayTimes]:
    """Per-day times stored for these commutes; a commute with none uses the same times every day."""
    ids = list(sub_ids)
    out: dict[uuid.UUID, DayTimes] = {}
    if not ids:
        return out
    c = CommuteDayTime
    for row in (await session.execute(select(c).where(c.subscription_id.in_(ids)))).scalars():
        out.setdefault(row.subscription_id, {})[row.weekday] = (row.outbound_time, row.return_time)
    return out


def effective_days(sub: RecurringSubscription, rows: DayTimes | None) -> DayTimes:
    if rows:
        return dict(sorted(rows.items()))
    return {i: (sub.outbound_time, sub.return_time) for i in range(7) if sub.days_mask & (1 << i)}


def _select_views():
    s = RecurringSubscription
    return select(s, func.ST_Y(s.pickup_geom), func.ST_X(s.pickup_geom),
                  func.ST_Y(s.dropoff_geom), func.ST_X(s.dropoff_geom))


async def _views(session: AsyncSession, rows) -> list[CommuteView]:
    per_day = await day_rows(session, (r[0].id for r in rows))
    return [CommuteView(r[0], (r[1], r[2]), (r[3], r[4]), effective_days(r[0], per_day.get(r[0].id)))
            for r in rows]


async def list_commutes(session: AsyncSession, rider_id: uuid.UUID) -> list[CommuteView]:
    rows = await session.execute(_select_views().where(RecurringSubscription.rider_id == rider_id)
                                 .order_by(RecurringSubscription.created_at))
    return await _views(session, rows.all())


async def get_commute(session: AsyncSession, rider_id: uuid.UUID, commute_id: uuid.UUID) -> CommuteView:
    row = (await session.execute(_select_views().where(RecurringSubscription.id == commute_id,
                                                       RecurringSubscription.rider_id == rider_id))).first()
    if row is None:
        raise AppError(ErrorCode.NOT_FOUND, "Commute not found.")
    return (await _views(session, [row]))[0]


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


def _apply(sub: RecurringSubscription, body, days: DayTimes) -> None:
    sub.pickup_geom = point(body.pickup.point.lat, body.pickup.point.lng)
    sub.pickup_label = body.pickup.label
    sub.dropoff_geom = point(body.dropoff.point.lat, body.dropoff.point.lng)
    sub.dropoff_label = body.dropoff.label
    sub.days_mask = _mask(days)
    # The first commute day's times; with a per-day schedule the rows in commute_day_times decide each day.
    sub.outbound_time, sub.return_time = days[min(days)]
    sub.start_date = body.start_date
    sub.end_date = body.end_date


async def _save_days(session: AsyncSession, sub_id: uuid.UUID, body, days: DayTimes) -> None:
    c = CommuteDayTime
    await session.execute(c.__table__.delete().where(c.subscription_id == sub_id))
    if body.schedule is not None:
        await session.execute(insert(c).values([
            {"subscription_id": sub_id, "weekday": i, "outbound_time": o, "return_time": r}
            for i, (o, r) in days.items()]))


async def create_commute(session: AsyncSession, rider_id: uuid.UUID, body, now: datetime) -> uuid.UUID:
    today = rec.local_today(now)
    days = _validate(body, today)
    await _check_overlap(session, rider_id, body, _mask(days), None)
    sub = RecurringSubscription(id=uuid.uuid4(), rider_id=rider_id, status="active")
    _apply(sub, body, days)
    session.add(sub)
    await session.flush()
    await _save_days(session, sub.id, body, days)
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
    days = _validate(body, today, keep_start=view.sub.start_date)
    await _check_overlap(session, rider_id, body, _mask(days), commute_id)
    _apply(view.sub, body, days)
    await _drop_unlocked_rides(session, commute_id, now, cancel=False)
    await session.flush()
    await _save_days(session, commute_id, body, days)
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
    subs = list((await session.execute(q)).scalars())
    per_day = await day_rows(session, (sub.id for sub in subs))
    for sub in subs:
        days = effective_days(sub, per_day.get(sub.id))
        for day in rec.service_dates(sub.days_mask, sub.start_date, sub.end_date, frm, to):
            out_t, ret_t = days.get(day.weekday(), (sub.outbound_time, sub.return_time))
            legs = [("outbound", out_t)] + ([("return", ret_t)] if ret_t else [])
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
