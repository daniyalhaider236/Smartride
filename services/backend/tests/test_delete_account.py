"""Account deletion anonymises the person and releases everything ahead (owner decision 2026-12-07, G-13).
Sunday data only."""

from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

from tests.conftest import TEST_PREFIX, FakeIdentity
from tests.test_matching import (  # noqa: F401 - the autouse guard keeps these tests off real data
    ON_ROUTE, SAT_MORNING, SUNDAY, make_driver, make_rider, run, sunday_is_free_of_real_data)

from app.core.config import get_settings


async def _sql(query, **params):
    engine = create_async_engine(get_settings().database_url.get_secret_value())
    async with engine.begin() as conn:
        rows = (await conn.execute(text(query), params)).mappings().all()
    await engine.dispose()
    return rows


async def _relink_for_cleanup(user_id):
    """Deleted accounts lose their test uid; give it back so the fixture's cleanup removes the rows."""
    await _sql("UPDATE users SET firebase_uid = :u WHERE id = :id RETURNING id",
               u=f"{TEST_PREFIX}deleted-{user_id}", id=user_id)


async def _me(client, h):
    return (await client.get("/api/v1/me", headers=h)).json()["data"]


async def test_rider_deletion_anonymises_and_frees_the_seat(client, firebase_token, at):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    await run(client, driver)
    rider_id = (await _me(client, rider))["id"]
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=driver)).json()["data"][0]
    assert len(trip["members"]) == 1

    r = await client.delete("/api/v1/me", headers=rider)
    assert r.status_code == 200 and r.json()["data"] == {"deleted": True}
    try:
        assert (await client.get("/api/v1/me", headers=rider)).status_code == 401  # old access token is dead
        user = (await _sql("SELECT firebase_uid, phone_e164, display_name, is_active FROM users WHERE id = :id",
                           id=rider_id))[0]
        assert user["firebase_uid"] == f"deleted:{rider_id}" and user["phone_e164"] is None
        assert user["display_name"] is None and user["is_active"] is False
        assert FakeIdentity.deleted and FakeIdentity.deleted[-1].startswith(TEST_PREFIX)

        rides = await _sql("SELECT status FROM daily_ride_instances WHERE rider_id = :id", id=rider_id)
        assert rides and all(r["status"] == "cancelled" for r in rides)
        commute = await _sql("SELECT status, pickup_label FROM recurring_subscriptions WHERE rider_id = :id",
                             id=rider_id)
        assert commute[0]["status"] == "cancelled" and commute[0]["pickup_label"] is None
        after = (await client.get(f"/api/v1/trips/{trip['id']}", headers=driver)).json()["data"]
        assert after["members"] == [] or all(m["status"] == "removed" for m in after["members"])
        seats = await _sql("SELECT active_seats FROM trips WHERE id = :id", id=trip["id"])
        assert seats[0]["active_seats"] == 0
    finally:
        await _relink_for_cleanup(rider_id)


async def test_driver_deletion_returns_riders_to_matching(client, firebase_token, at):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    await run(client, driver)
    driver_id = (await _me(client, driver))["id"]
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=driver)).json()["data"][0]

    assert (await client.delete("/api/v1/me", headers=driver)).status_code == 200
    try:
        assert (await _sql("SELECT status FROM trips WHERE id = :id", id=trip["id"]))[0]["status"] == "cancelled"
        ride = [r for r in (await client.get("/api/v1/rides", headers=rider)).json()["data"]
                if r["service_date"] == SUNDAY and r["leg"] == "outbound"][0]
        assert ride["status"] == "confirmed"  # back in the pool for the next matching run
        assert not await _sql("SELECT 1 FROM driver_availability WHERE driver_id = :id", id=driver_id)
        assert (await _sql("SELECT plate, is_active FROM vehicles WHERE driver_id = :id", id=driver_id))[0] == {
            "plate": "REMOVED", "is_active": False}
    finally:
        await _relink_for_cleanup(driver_id)


async def test_deletion_refused_during_a_trip(client, firebase_token, at):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    await run(client, driver)
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=driver)).json()["data"][0]
    assert (await client.post(f"/api/v1/trips/{trip['id']}/start", headers=driver)).status_code == 200

    for h in (driver, rider):
        r = await client.delete("/api/v1/me", headers=h)
        assert r.status_code == 409 and r.json()["error"]["code"] == "CONFLICT"
        assert (await client.get("/api/v1/me", headers=h)).status_code == 200
