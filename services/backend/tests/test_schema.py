"""Database invariants from DDR-0001 and ADR-0002, checked against the migrated schema.

Each test runs in a transaction that is rolled back.
"""

import uuid
from datetime import date, datetime, time, UTC

import pytest
from sqlalchemy import select, text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine

from app.core.config import get_settings
from app.db import models as m

LAHORE_WAPDA = "SRID=4326;POINT(74.2648 31.4321)"
COMSATS = "SRID=4326;POINT(74.2116 31.4019)"


@pytest.fixture
async def session():
    engine = create_async_engine(get_settings().database_url.get_secret_value())
    async with engine.connect() as conn:
        tx = await conn.begin()
        s = AsyncSession(bind=conn, expire_on_commit=False)
        try:
            yield s
        finally:
            await s.close()
            await tx.rollback()
    await engine.dispose()


async def _rider_with_commute(s: AsyncSession):
    rider = m.User(firebase_uid=f"test-{uuid.uuid4()}", display_name="Ayesha")
    s.add(rider)
    await s.flush()
    sub = m.RecurringSubscription(
        rider_id=rider.id, pickup_geom=LAHORE_WAPDA, dropoff_geom=COMSATS,
        days_mask=0b0011111, outbound_time=time(8, 0), start_date=date(2026, 12, 7),
    )
    s.add(sub)
    await s.flush()
    return rider, sub


def _ride(rider, sub, d=date(2026, 12, 8)):
    return m.DailyRideInstance(
        subscription_id=sub.id, rider_id=rider.id, service_date=d, leg="outbound",
        pickup_time=time(8, 0), confirm_deadline=datetime(2026, 12, 7, 17, 0, tzinfo=UTC),
    )


async def test_ride_instance_is_unique_per_subscription_date_leg(session):
    rider, sub = await _rider_with_commute(session)
    session.add(_ride(rider, sub))
    await session.flush()
    session.add(_ride(rider, sub))
    with pytest.raises(IntegrityError):
        await session.flush()


async def test_active_seats_cannot_exceed_capacity(session):
    driver = m.User(firebase_uid=f"test-{uuid.uuid4()}", roles=["rider", "driver"], active_role="driver")
    session.add(driver)
    await session.flush()
    session.add(m.DriverProfile(user_id=driver.id))
    await session.flush()
    car = m.Vehicle(driver_id=driver.id, make_model="Suzuki Cultus", plate="LEA-1234", seats=3)
    session.add(car)
    await session.flush()
    session.add(m.Trip(driver_id=driver.id, vehicle_id=car.id, service_date=date(2026, 12, 8),
                       leg="outbound", capacity=3, active_seats=4))
    with pytest.raises(IntegrityError):
        await session.flush()


async def test_geography_distance_is_in_metres(session):
    _, sub = await _rider_with_commute(session)
    metres = (await session.execute(
        select(text("ST_Distance(pickup_geom::geography, dropoff_geom::geography)"))
        .select_from(m.RecurringSubscription).where(m.RecurringSubscription.id == sub.id)
    )).scalar_one()
    assert 5_000 < metres < 7_500  # Wapda Town to COMSATS Lahore is roughly 6 km


async def test_spatial_indexes_exist(session):
    rows = (await session.execute(text(
        "SELECT indexname FROM pg_indexes WHERE indexdef ILIKE '%USING gist%'"
    ))).scalars().all()
    for name in ["idx_subscriptions_pickup", "idx_subscriptions_dropoff", "idx_availability_origin",
                 "idx_availability_destination", "idx_trips_route_line"]:
        assert name in rows
