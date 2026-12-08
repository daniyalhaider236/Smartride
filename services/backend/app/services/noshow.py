"""Rider no-show prediction and mitigation (Task-5.7; documentation FR07-01..03, UC07, TC-07).

- `score_rides` (nightly, 22:40 PKT): P(no-show) for every assigned ride of a date, from the rider's real record and
  the calibrated model; rule-based fallback if the model is missing (UC07 exception).
- `tick` (worker, every minute): P >= 0.65 and pickup within 60 min -> high-priority reminder (FR07-02); no answer
  15 min after the reminder -> pre-alert the nearest standby driver (FR07-03). Both go through the outbox.
- `confirm_coming`: the rider answers "I'm coming" -> case closed, no standby alert (TC-07 step 4).
"""

import uuid
from datetime import date, datetime, timedelta

from sqlalchemy import select, text
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import DailyRideInstance, RideRisk, User
from app.domain.commutes import recurrence as rec
from app.ml import noshow_model as nm
from app.services import outbox

REMIND_BEFORE = timedelta(minutes=60)
STANDBY_AFTER = timedelta(minutes=15)

_RIDES = text("""
SELECT r.id, r.rider_id, r.service_date, r.leg, r.pickup_time, r.updated_at, s.start_date,
       (SELECT count(*) FROM trip_members m WHERE m.rider_id = r.rider_id AND m.status = 'no_show') AS past_no_shows,
       (SELECT count(*) FROM daily_ride_instances p WHERE p.rider_id = r.rider_id AND p.service_date < r.service_date
          AND p.status IN ('skipped', 'cancelled', 'completed', 'unassigned')) AS past_rides,
       (SELECT count(*) FROM daily_ride_instances p WHERE p.rider_id = r.rider_id AND p.service_date < r.service_date
          AND p.status IN ('skipped', 'cancelled')) AS past_cancelled
FROM daily_ride_instances r JOIN recurring_subscriptions s ON s.id = r.subscription_id
WHERE r.service_date = :d AND r.status = 'assigned' AND (CAST(:only AS uuid[]) IS NULL OR r.rider_id = ANY(:only))
""")

# Nearest standby: an active driver whose route runs that weekday, not the assigned driver nor the rider, ranked by
# the distance from the rider's pickup for this leg to the driver's route (geography, metres).
_STANDBY = text("""
SELECT a.driver_id, ST_Distance(
         (CASE WHEN r.leg = 'return' THEN s.dropoff_geom ELSE s.pickup_geom END)::geography,
         ST_MakeLine(a.origin_geom, a.destination_geom)::geography) AS metres
FROM daily_ride_instances r
JOIN recurring_subscriptions s ON s.id = r.subscription_id
LEFT JOIN trips t ON t.id = r.trip_id
JOIN driver_availability a ON a.is_active AND (a.days_mask & :bit) <> 0
JOIN users u ON u.id = a.driver_id AND u.is_active
WHERE r.id = :ride AND a.driver_id <> r.rider_id AND (t.driver_id IS NULL OR a.driver_id <> t.driver_id)
ORDER BY metres, a.driver_id LIMIT 1
""")


def pickup_at(service_date: date, pickup_time) -> datetime:
    return datetime.combine(service_date, pickup_time, tzinfo=rec.PKT)


async def score_rides(session: AsyncSession, service_date: date, now: datetime,
                      only_riders: list[uuid.UUID] | None = None) -> dict:
    model = nm.load()
    rows = (await session.execute(_RIDES, {"d": service_date, "only": only_riders})).all()
    high = 0
    for r in rows:
        at = pickup_at(r.service_date, r.pickup_time)
        cancel_rate = r.past_cancelled / r.past_rides if r.past_rides else 0.0
        if model is not None:
            x = nm.features((at - r.updated_at).total_seconds() / 3600, cancel_rate, r.past_no_shows,
                            r.service_date.weekday(), r.pickup_time.hour + r.pickup_time.minute / 60,
                            False,  # rain: no weather source yet (design note); recorded as rain_known = false
                            (r.service_date - r.start_date).days / 7)
            p, version = model.predict(x), model.version
        else:
            p, version = nm.rule_risk(cancel_rate, r.past_no_shows), "rule_fallback"
        high += p >= nm.THRESHOLD
        values = {"p_no_show": p, "model": version, "rain_known": False, "computed_at": now}
        await session.execute(insert(RideRisk).values(ride_id=r.id, **values)
                              .on_conflict_do_update(index_elements=["ride_id"], set_=values))
    return {"rides_scored": len(rows), "model": model.version if model else "rule_fallback",
            "high_risk": high}


async def tick(session: AsyncSession, now: datetime, only_riders: list[uuid.UUID] | None = None) -> dict:
    """Send due reminders and standby pre-alerts. Idempotent: each step is stamped on the risk row."""
    today = rec.local_today(now)
    q = (select(RideRisk, DailyRideInstance).join(DailyRideInstance, DailyRideInstance.id == RideRisk.ride_id)
         .where(DailyRideInstance.service_date.in_((today, today + timedelta(days=1))),
                DailyRideInstance.status == "assigned", RideRisk.confirmed_at.is_(None))
         .with_for_update(of=RideRisk, skip_locked=True))
    if only_riders is not None:
        q = q.where(DailyRideInstance.rider_id.in_(only_riders))
    reminders = standbys = 0
    for risk, ride in (await session.execute(q)).all():
        at = pickup_at(ride.service_date, ride.pickup_time)
        if at <= now:
            continue
        hhmm = ride.pickup_time.strftime("%H:%M")
        if risk.reminder_sent_at is None and risk.p_no_show >= nm.THRESHOLD and at - now <= REMIND_BEFORE:
            await outbox.enqueue(session, ride.rider_id, "noshow_reminder", f"Pickup at {hhmm}: are you coming?",
                                 "Your driver will be on the way soon. Open SmartRide and tap \"I'm coming\", or "
                                 "skip if your plans changed.", f"noshow:{ride.id}:reminder",
                                 {"ride_id": str(ride.id), "route": "/rides"}, at)
            risk.reminder_sent_at = now
            reminders += 1
        elif (risk.reminder_sent_at is not None and risk.standby_alerted_at is None
              and now - risk.reminder_sent_at >= STANDBY_AFTER):
            row = (await session.execute(_STANDBY, {"ride": ride.id, "bit": 1 << ride.service_date.weekday()})).first()
            risk.standby_alerted_at = now
            if row is not None:
                risk.standby_driver_id = row.driver_id
                await outbox.enqueue(session, row.driver_id, "standby_alert", f"Standby: a rider may need a seat at {hhmm}",
                                     f"A rider about {row.metres / 1000:.1f} km from your route has not confirmed "
                                     "their pickup. Be ready in case SmartRide asks you to take them.",
                                     f"noshow:{ride.id}:standby", {"ride_id": str(ride.id)}, at)
                standbys += 1
    await session.flush()
    return {"reminders": reminders, "standby_alerts": standbys}


async def confirm_coming(session: AsyncSession, user: User, ride_id: uuid.UUID, now: datetime) -> DailyRideInstance:
    ride = await session.get(DailyRideInstance, ride_id)
    if ride is None or ride.rider_id != user.id:
        raise AppError(ErrorCode.NOT_FOUND, "Ride not found.")
    if ride.status != "assigned":
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "This ride is not waiting for a pickup.")
    values = {"confirmed_at": now}
    await session.execute(insert(RideRisk).values(ride_id=ride.id, p_no_show=0.0, model="rider_confirmed",
                                                  computed_at=now, confirmed_at=now)
                          .on_conflict_do_update(index_elements=["ride_id"], set_=values))
    return ride


async def open_checks(session: AsyncSession, ride_ids: list[uuid.UUID]) -> set[uuid.UUID]:
    """Rides whose reminder is out and not yet answered: the app shows "Are you coming?"."""
    if not ride_ids:
        return set()
    rows = (await session.execute(select(RideRisk.ride_id).where(
        RideRisk.ride_id.in_(ride_ids), RideRisk.reminder_sent_at.is_not(None),
        RideRisk.confirmed_at.is_(None)))).scalars()
    return set(rows)
