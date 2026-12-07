"""Transactional outbox (Task-2.7; ADR-0002 §2.3 persist-before-fanout, FR14-02).

Every notification is written here inside the same transaction as the event that causes it, and is sent only by the
relay (Task-3.8) after that transaction commits. `dedup_key` makes enqueueing idempotent: a re-run never sends twice.
The three documented kinds (FR14-02): the 20:00 confirmation reminder, the 22:30 assignment notice, safety alerts.
"""

import uuid
from collections import defaultdict
from datetime import date, datetime, time, timedelta

from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.models import DailyRideInstance, Outbox, Trip, TripMember, User, Vehicle
from app.domain.commutes import recurrence as rec
from app.services.trips import first_name

SAFETY_TTL = timedelta(minutes=30)
LEG_NAME = {"outbound": "Morning", "return": "Return"}


def day_label(d: date) -> str:
    return f"{d.strftime('%a')} {d.day} {d.strftime('%b')}"


def _hhmm(t: time | None) -> str:
    return t.strftime("%H:%M") if t else "--:--"


async def enqueue(session: AsyncSession, user_id: uuid.UUID | None, kind: str, title: str, body: str, dedup_key: str,
                  data: dict | None = None, expires_at: datetime | None = None, *, channel: str = "push",
                  phone: str | None = None) -> bool:
    """Add one notification: a push to `user_id`, or (channel "sms") a text to `phone`.
    Returns False when the same dedup_key was already queued."""
    res = await session.execute(insert(Outbox).values(
        id=uuid.uuid4(), channel=channel, user_id=user_id, phone=phone, kind=kind, title=title[:120], body=body[:400],
        data={"kind": kind, **(data or {})}, dedup_key=dedup_key, expires_at=expires_at,
    ).on_conflict_do_nothing(index_elements=["dedup_key"]).returning(Outbox.id))
    queued = res.first() is not None
    if queued:
        session.info["outbox_queued"] = True  # lets the endpoint nudge the relay after commit
    return queued


async def safety_alert(session: AsyncSession, trip: Trip, event_id: uuid.UUID, anomaly_type: str,
                       now: datetime) -> int:
    """Task-5.4 incident -> push to every rider still on the trip (AIDR-0003 §2.3)."""
    riders = (await session.execute(select(TripMember.rider_id).where(
        TripMember.trip_id == trip.id, TripMember.status.in_(("waiting", "driver_arrived", "onboard"))))).scalars()
    body = ("Your car has left the planned route. SmartRide has recorded it. If you feel unsafe, hold SOS."
            if anomaly_type == "DEVIATION_ANOMALY" else
            "Your car has been stopped for 5 minutes away from any pickup. If you feel unsafe, hold SOS.")
    n = 0
    for rider in riders:
        n += await enqueue(session, rider, "safety_alert", "Safety alert on your ride", body,
                           f"safety:{event_id}:{rider}", {"trip_id": str(trip.id), "event_id": str(event_id),
                                                         "type": anomaly_type}, now + SAFETY_TTL)
    return n


async def confirm_reminders(session: AsyncSession, service_date: date) -> int:
    """20:00 reminder (FR14-02): every rider with an open ride on `service_date`; expires at the 22:00 lock."""
    r = DailyRideInstance
    rows = (await session.execute(select(r.rider_id, r.leg, r.pickup_time).where(
        r.service_date == service_date, r.status == "scheduled").order_by(r.pickup_time))).all()
    first: dict[uuid.UUID, time] = {}
    for rider, _leg, pickup in rows:
        first.setdefault(rider, pickup)
    deadline = rec.confirm_deadline(service_date)
    n = 0
    for rider, pickup in first.items():
        n += await enqueue(session, rider, "confirm_reminder", f"Travelling {day_label(service_date)}?",
                           f"You're down for pickup at {_hhmm(pickup)}. Skip by 10 PM if you're not going; "
                           "otherwise you're confirmed.", f"confirm:{service_date}:{rider}",
                           {"service_date": service_date.isoformat(), "route": "/rides"}, deadline)
    return n


async def assignment_notices(session: AsyncSession, service_date: date, legs: list[str]) -> int:
    """22:30 notice after the binding run (FR14-02): each rider's outcome and each driver's riders, one per person."""
    expires = datetime.combine(service_date, time(9, 0), tzinfo=rec.PKT)
    key_legs = "-".join(sorted(legs))
    r = DailyRideInstance
    rows = (await session.execute(
        select(r.rider_id, r.leg, r.status, r.pickup_time, Trip.driver_id, Vehicle.make_model, Vehicle.colour,
               Vehicle.plate)
        .outerjoin(Trip, Trip.id == r.trip_id).outerjoin(Vehicle, Vehicle.id == Trip.vehicle_id)
        .where(r.service_date == service_date, r.leg.in_(legs), r.status.in_(("assigned", "unassigned")))
        .order_by(r.leg))).all()
    drivers = {u.id: u for u in (await session.execute(select(User).where(
        User.id.in_({x.driver_id for x in rows if x.driver_id})))).scalars()}
    per_rider: dict[uuid.UUID, list] = defaultdict(list)
    for x in rows:
        per_rider[x.rider_id].append(x)
    n = 0
    for rider, legs_rows in per_rider.items():
        parts, missing = [], []
        for x in legs_rows:
            if x.status == "assigned":
                car = " ".join(p for p in (x.colour, x.make_model) if p)
                parts.append(f"{LEG_NAME[x.leg]}: {first_name(drivers.get(x.driver_id))}, {car} {x.plate}, "
                             f"pickup {_hhmm(x.pickup_time)}.")
            else:
                missing.append(LEG_NAME[x.leg].lower())
        if missing:
            parts.append(f"No driver was found for your {' and '.join(missing)} ride.")
        title = (f"Your ride for {day_label(service_date)} is set" if not missing
                 else f"Your rides for {day_label(service_date)}")
        n += await enqueue(session, rider, "assignment", title, " ".join(parts),
                           f"assignment:{service_date}:{key_legs}:{rider}",
                           {"service_date": service_date.isoformat(), "route": "/rides"}, expires)
    trips = (await session.execute(select(Trip).where(
        Trip.service_date == service_date, Trip.leg.in_(legs), Trip.status == "planned", Trip.active_seats > 0)
        .order_by(Trip.leg))).scalars().all()
    per_driver: dict[uuid.UUID, list[Trip]] = defaultdict(list)
    for t in trips:
        per_driver[t.driver_id].append(t)
    for driver, ts in per_driver.items():
        parts = []
        for t in ts:
            first_pick = (await session.execute(select(TripMember.planned_pickup_time).where(
                TripMember.trip_id == t.id, TripMember.status != "removed").order_by(TripMember.pickup_order)
                .limit(1))).scalar_one_or_none()
            parts.append(f"{LEG_NAME[t.leg]}: {t.active_seats} rider{'s' if t.active_seats != 1 else ''}, "
                         f"first pickup {_hhmm(first_pick)}.")
        n += await enqueue(session, driver, "assignment", f"Your trips for {day_label(service_date)}", " ".join(parts),
                           f"assignment:{service_date}:{key_legs}:{driver}",
                           {"service_date": service_date.isoformat(), "route": "/trips"}, expires)
    return n


SOS_SMS_TTL = timedelta(hours=1)


async def sos_fanout(session: AsyncSession, reporter: User, event_id: uuid.UUID, alert_id: str, link: str,
                     when: datetime) -> int:
    """Vector 1 of the SOS (FR12-02): queue, in the SOS transaction, a push to every emergency contact who has a
    SmartRide account and a text to every contact. Nothing more is needed from the rider."""
    from app.db.models import EmergencyContact  # local import keeps the module order simple

    contacts = (await session.execute(select(EmergencyContact).where(EmergencyContact.user_id == reporter.id)
                                      .order_by(EmergencyContact.position))).scalars().all()
    name = first_name(reporter) or "A SmartRide rider"
    local = when.astimezone(rec.PKT).strftime("%H:%M")
    text = f"SOS from {name} on SmartRide at {local}. Live location: {link} . Call them, or police on 15."
    accounts = {u.phone_e164: u.id for u in (await session.execute(select(User).where(
        User.phone_e164.in_([c.phone_e164 for c in contacts]), User.is_active.is_(True),
        User.id != reporter.id))).scalars()}
    n = 0
    for c in contacts:
        if c.phone_e164 in accounts:
            n += await enqueue(session, accounts[c.phone_e164], "sos_alert", f"SOS from {name}",
                               f"{name} raised an SOS at {local}. Open the live location and call them.",
                               f"sos:{event_id}:push:{c.phone_e164}", {"alert_id": alert_id, "link": link},
                               when + SOS_SMS_TTL)
        n += await enqueue(session, None, "sos_sms", f"SOS from {name}", text, f"sos:{event_id}:sms:{c.phone_e164}",
                           {"alert_id": alert_id}, when + SOS_SMS_TTL, channel="sms", phone=c.phone_e164)
    return n
