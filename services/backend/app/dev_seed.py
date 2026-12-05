"""Demo data around the real accounts on this machine (Task-2.8, prototype). Run: `python -m app.dev_seed`.

For every real rider commute it adds a demo driver going the same way at the same times, and for every real
driver route it adds two demo riders along it. Demo accounts have firebase_uid `demo-...`, no phone number and
cannot sign in. Safe to re-run: it updates the same demo accounts. Development only.
"""

import asyncio
import hashlib
from datetime import date, datetime, timedelta

from sqlalchemy import func, select, text
from sqlalchemy.dialects.postgresql import insert

from app.core.config import get_settings
from app.core.db import get_engine, get_sessionmaker
from app.db.models import DriverAvailability, DriverProfile, RecurringSubscription, User, Vehicle
from app.services.commutes import point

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
    await get_engine().dispose()
    return made


if __name__ == "__main__":
    print(asyncio.run(seed()))
