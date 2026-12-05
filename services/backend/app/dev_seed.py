"""Demo data for the prototype (Task-2.8). Development only.

    python -m app.dev_seed                    # demo people around the real accounts (safe to re-run)
    python -m app.dev_seed --reset --match    # demo state in one command (scripts/dev/reset-demo.ps1)

Three parts:
- City fixture: three fixed Lahore corridors, each with one demo driver and riders along it, Monday to Saturday,
  so the matcher has work even on an empty database.
- Around real accounts: for every real rider commute a demo driver going the same way at the same times, and for
  every real driver route two demo riders along it.
- `--reset` first removes every demo account and all trips from today on, and puts real riders' upcoming rides
  back to their pre-matching state (a skip stays a skip). Real accounts, commutes, routes and past trips are kept.
  `--match` then creates the coming week's rides and matches through the real accounts' next ride day;
  later days stay open for the skip/confirm part of the demo.
Demo accounts have firebase_uid `demo-...`, no phone number and cannot sign in.
"""

import asyncio
import hashlib
import sys
from datetime import UTC, date, datetime, timedelta

from sqlalchemy import func, select, text
from sqlalchemy.dialects.postgresql import insert

from app.core.config import get_settings
from app.core.db import get_engine, get_sessionmaker
from app.db.models import DriverAvailability, DriverProfile, RecurringSubscription, User, Vehicle
from app.domain.commutes.recurrence import local_today
from app.services.commutes import ensure_rides, lock_due_rides, parse_hhmm, point
from app.services.matching import run_matching

DRIVER_NAMES = ["Bilal Ahmed", "Hamza Tariq", "Usman Ali", "Saad Malik"]
RIDER_NAMES = ["Ayesha Khan", "Sara Iqbal", "Zainab Raza", "Hina Shah", "Maryam Javed", "Fatima Noor"]
CARS = [("Suzuki Cultus", "White", "LEA-2231"), ("Toyota Corolla", "Silver", "LEB-8410"),
        ("Honda City", "Grey", "LED-5572"), ("Suzuki Alto", "Red", "LEF-1096")]


def _uid(*parts) -> str:
    return "demo-" + hashlib.sha1("|".join(map(str, parts)).encode()).hexdigest()[:20]


def _shift(t, minutes):
    return (datetime.combine(date.today(), t) + timedelta(minutes=minutes)).time()


async def _user(session, uid, name, role):
    await session.execute(insert(User).values(firebase_uid=uid, display_name=name, roles=["rider", role]
                                              if role == "driver" else ["rider"], active_role=role)
                          .on_conflict_do_update(index_elements=["firebase_uid"], set_={"display_name": name}))
    return (await session.execute(select(User).where(User.firebase_uid == uid))).scalar_one()


async def seed() -> dict:
    if not get_settings().is_development:
        raise SystemExit("dev_seed runs only with APP_ENV=development")
    made = {"demo_drivers": 0, "demo_riders": 0}
    async with get_sessionmaker()() as session:
        real = User.firebase_uid.not_like("demo-%") & User.firebase_uid.not_like("pytest-%")
        s = RecurringSubscription
        commutes = (await session.execute(
            select(s, func.ST_Y(s.pickup_geom), func.ST_X(s.pickup_geom), func.ST_Y(s.dropoff_geom),
                   func.ST_X(s.dropoff_geom)).join(User, User.id == s.rider_id).where(real, s.status == "active"))).all()
        for i, (c, plat, plng, dlat, dlng) in enumerate(commutes):
            name = DRIVER_NAMES[i % len(DRIVER_NAMES)]
            make, colour, plate = CARS[i % len(CARS)]
            u = await _user(session, _uid("driver", c.id), name, "driver")
            await session.execute(insert(DriverProfile).values(user_id=u.id).on_conflict_do_nothing())
            if not (await session.execute(select(Vehicle).where(Vehicle.driver_id == u.id))).first():
                session.add(Vehicle(driver_id=u.id, make_model=make, colour=colour, plate=plate, seats=3))
            values = {"origin_geom": point(plat, plng), "origin_label": "Demo start",
                      "destination_geom": point(dlat, dlng), "destination_label": "Demo destination",
                      "days_mask": c.days_mask, "outbound_start": _shift(c.outbound_time, -30),
                      "outbound_end": _shift(c.outbound_time, 30),
                      "return_start": _shift(c.return_time, -30) if c.return_time else None,
                      "return_end": _shift(c.return_time, 30) if c.return_time else None,
                      "seats": 3, "is_active": True}
            await session.execute(insert(DriverAvailability).values(driver_id=u.id, **values)
                                  .on_conflict_do_update(index_elements=["driver_id"], set_=values))
            made["demo_drivers"] += 1

        a = DriverAvailability
        routes = (await session.execute(text("""
            SELECT a.id, a.days_mask, a.outbound_start, a.return_start,
                   ST_Y(ST_LineInterpolatePoint(l, 0.25)) AS y1, ST_X(ST_LineInterpolatePoint(l, 0.25)) AS x1,
                   ST_Y(ST_LineInterpolatePoint(l, 0.60)) AS y2, ST_X(ST_LineInterpolatePoint(l, 0.60)) AS x2,
                   ST_Y(ST_LineInterpolatePoint(l, 0.97)) AS yd, ST_X(ST_LineInterpolatePoint(l, 0.97)) AS xd
            FROM (SELECT a.*, ST_MakeLine(a.origin_geom, a.destination_geom) AS l FROM driver_availability a
                  JOIN users u ON u.id = a.driver_id
                  WHERE u.firebase_uid NOT LIKE 'demo-%' AND u.firebase_uid NOT LIKE 'pytest-%') a
        """))).all()
        for i, r in enumerate(routes):
            for k, (lat, lng, label) in enumerate([(r.y1, r.x1, "Demo stop A"), (r.y2, r.x2, "Demo stop B")]):
                name = RIDER_NAMES[(2 * i + k) % len(RIDER_NAMES)]
                u = await _user(session, _uid("rider", r.id, k), name, "rider")
                sub = (await session.execute(select(s).where(s.rider_id == u.id))).scalar_one_or_none()
                if sub is None:
                    sub = RecurringSubscription(rider_id=u.id, start_date=date.today(), status="active")
                    session.add(sub)
                sub.pickup_geom, sub.pickup_label = point(lat, lng), label
                sub.dropoff_geom, sub.dropoff_label = point(r.yd, r.xd), "Demo drop-off"
                sub.days_mask = r.days_mask
                sub.outbound_time = _shift(r.outbound_start, 10 + 5 * k)
                sub.return_time = _shift(r.return_start, 10 + 5 * k) if r.return_start else None
                made["demo_riders"] += 1
        await session.commit()
    return made


# (name, (lat, lng), name, (lat, lng)) corridors; riders sit along each one.
CITY = [
    ("DHA Phase 5", (31.4626, 74.4089), "Liberty Market", (31.5104, 74.3436)),
    ("Johar Town", (31.4697, 74.2728), "GPO Mall Road", (31.5675, 74.3125)),
    ("Model Town", (31.4835, 74.3256), "UET Lahore", (31.5781, 74.3577)),
]
CITY_DAYS = 0b0111111  # Monday to Saturday (bit 0 = Monday)
CITY_RIDERS = [(0.20, "07:45", "17:05"), (0.45, "07:55", "17:10"), (0.70, "08:05", "17:15")]


def _along(a, b, f):
    return a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f


async def seed_city(session, today: date) -> dict:
    made = {"city_drivers": 0, "city_riders": 0}
    for i, (o_name, o, d_name, d) in enumerate(CITY):
        make, colour, plate = CARS[(i + 1) % len(CARS)]
        u = await _user(session, _uid("city-driver", i), DRIVER_NAMES[(i + 1) % len(DRIVER_NAMES)], "driver")
        await session.execute(insert(DriverProfile).values(user_id=u.id).on_conflict_do_nothing())
        if not (await session.execute(select(Vehicle).where(Vehicle.driver_id == u.id))).first():
            session.add(Vehicle(driver_id=u.id, make_model=make, colour=colour, plate=plate, seats=3))
        values = {"origin_geom": point(*o), "origin_label": o_name, "destination_geom": point(*d),
                  "destination_label": d_name, "days_mask": CITY_DAYS,
                  "outbound_start": parse_hhmm("07:30"), "outbound_end": parse_hhmm("08:30"),
                  "return_start": parse_hhmm("16:45"), "return_end": parse_hhmm("17:45"), "seats": 3, "is_active": True}
        await session.execute(insert(DriverAvailability).values(driver_id=u.id, **values)
                              .on_conflict_do_update(index_elements=["driver_id"], set_=values))
        made["city_drivers"] += 1
        for k, (f, out_t, ret_t) in enumerate(CITY_RIDERS):
            r = await _user(session, _uid("city-rider", i, k), RIDER_NAMES[(3 * i + k) % len(RIDER_NAMES)], "rider")
            s = RecurringSubscription
            sub = (await session.execute(select(s).where(s.rider_id == r.id))).scalar_one_or_none()
            if sub is None:
                sub = RecurringSubscription(rider_id=r.id, start_date=today, status="active")
                session.add(sub)
            sub.pickup_geom, sub.pickup_label = point(*_along(o, d, f)), f"{o_name} stop {k + 1}"
            sub.dropoff_geom, sub.dropoff_label = point(*_along(o, d, 0.97)), d_name
            sub.days_mask, sub.status = CITY_DAYS, "active"
            sub.outbound_time, sub.return_time = parse_hhmm(out_t), parse_hhmm(ret_t)
            made["city_riders"] += 1
    return made


_DEMO = "(SELECT id FROM users WHERE firebase_uid LIKE 'demo-%')"
_RESET = [
    # Upcoming trips (any account) are rebuilt by matching; past trips stay as history.
    "DELETE FROM trip_members WHERE trip_id IN (SELECT id FROM trips WHERE service_date >= :today)",
    """UPDATE daily_ride_instances SET trip_id = NULL,
           status = CASE WHEN status = 'skipped' THEN 'skipped'
                         WHEN confirm_deadline <= :now THEN 'confirmed' ELSE 'scheduled' END
       WHERE service_date >= :today""",
    "DELETE FROM trips WHERE service_date >= :today",
    # Demo accounts and everything hanging off them, past included.
    f"DELETE FROM trip_members WHERE rider_id IN {_DEMO} OR trip_id IN (SELECT id FROM trips WHERE driver_id IN {_DEMO})",
    f"UPDATE daily_ride_instances SET trip_id = NULL WHERE trip_id IN (SELECT id FROM trips WHERE driver_id IN {_DEMO})",
    f"DELETE FROM trips WHERE driver_id IN {_DEMO}",
    f"DELETE FROM daily_ride_instances WHERE rider_id IN {_DEMO}",
    f"DELETE FROM users WHERE id IN {_DEMO}",  # cascades: commutes, driver profile, vehicle, availability
]


async def reset(now: datetime) -> None:
    async with get_sessionmaker()() as session:
        for sql in _RESET:
            await session.execute(text(sql), {"today": local_today(now), "now": now})
        await session.commit()


async def match_ahead(now: datetime, days: int = 7) -> dict:
    """Matches like the nightly run would have: today and each day up to the real accounts' next ride day.

    Later days stay open, so the demo can still show skip and confirm on them.
    """
    today = local_today(now)
    total = {"riders_assigned": 0, "trips_created": 0, "matched_through": today.isoformat()}
    async with get_sessionmaker()() as session:
        await ensure_rides(session, None, today, today + timedelta(days=days), now)
        await lock_due_rides(session, now)
        for i in range(days + 1):
            day = today + timedelta(days=i)
            r = await run_matching(session, day, ["outbound", "return"], now, job_name="matching_seed")
            total["riders_assigned"] += r["riders_assigned"]
            total["trips_created"] += r["trips_created"]
            total["matched_through"] = day.isoformat()
            real_ride = (await session.execute(text(
                "SELECT 1 FROM daily_ride_instances r JOIN users u ON u.id = r.rider_id "
                "WHERE r.service_date = :d AND u.firebase_uid NOT LIKE 'demo-%' AND u.firebase_uid NOT LIKE 'pytest-%' "
                "LIMIT 1"), {"d": day})).first()
            if i > 0 and real_ride:
                break
        await session.commit()
    return total


async def main(argv: list[str]) -> dict:
    if not get_settings().is_development:
        raise SystemExit("dev_seed runs only with APP_ENV=development")
    now = datetime.now(UTC)
    if "--reset" in argv:
        await reset(now)
    async with get_sessionmaker()() as session:
        result = await seed_city(session, local_today(now))
        await session.commit()
    result |= await seed()
    if "--match" in argv:
        result |= await match_ahead(now)
    await get_engine().dispose()
    return result


if __name__ == "__main__":
    print(asyncio.run(main(sys.argv[1:])))
