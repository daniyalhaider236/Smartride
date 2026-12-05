from datetime import UTC, datetime

import pytest

from tests.test_commutes import commute


@pytest.fixture
async def tomorrow(client, at, rider):
    await client.post("/api/v1/commutes", json=commute(return_time=None), headers=rider)
    rides = (await client.get("/api/v1/rides", headers=rider)).json()["data"]
    return rides[0]["id"], rides[1]["id"]  # today (locked), tomorrow (open)


async def test_skip_then_confirm_before_deadline(client, rider, tomorrow):
    _, rid = tomorrow
    r = await client.post(f"/api/v1/rides/{rid}/skip", headers=rider)
    assert r.status_code == 200 and r.json()["data"]["status"] == "skipped"
    r = await client.post(f"/api/v1/rides/{rid}/skip", headers=rider)
    assert r.json()["data"]["status"] == "skipped"  # repeat is harmless
    r = await client.post(f"/api/v1/rides/{rid}/confirm", headers={**rider, "Idempotency-Key": "k1"})
    assert r.json()["data"]["status"] == "confirmed"


async def test_locked_after_22_pkt(client, at, rider, tomorrow):
    today, rid = tomorrow
    r = await client.post(f"/api/v1/rides/{today}/skip", headers=rider)
    assert r.status_code == 409 and r.json()["error"]["code"] == "CONFIRMATION_LOCKED"
    at(datetime(2026, 12, 7, 17, 0, 1, tzinfo=UTC))  # Monday 22:00:01 PKT
    r = await client.post(f"/api/v1/rides/{rid}/skip", headers=rider)
    assert r.status_code == 409 and r.json()["error"]["details"]["status"] == "confirmed"
    rides = (await client.get("/api/v1/rides?from=2026-12-08&to=2026-12-08", headers=rider)).json()["data"]
    assert rides[0]["status"] == "confirmed"


async def test_skip_survives_the_lock(client, at, rider, tomorrow):
    _, rid = tomorrow
    await client.post(f"/api/v1/rides/{rid}/skip", headers=rider)
    at(datetime(2026, 12, 7, 18, 0, tzinfo=UTC))
    rides = (await client.get("/api/v1/rides?from=2026-12-08&to=2026-12-08", headers=rider)).json()["data"]
    assert rides[0]["status"] == "skipped"


async def test_cancelled_ride_cannot_be_confirmed(client, rider, tomorrow):
    _, rid = tomorrow
    cid = (await client.get("/api/v1/commutes", headers=rider)).json()["data"][0]["id"]
    await client.post(f"/api/v1/commutes/{cid}/cancel", headers=rider)
    r = await client.post(f"/api/v1/rides/{rid}/confirm", headers=rider)
    assert r.status_code == 409 and r.json()["error"]["code"] == "INVALID_STATE_TRANSITION"


async def test_other_rider_cannot_touch_ride(client, firebase_token, tomorrow):
    _, rid = tomorrow
    other = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": firebase_token()})
    h = {"Authorization": f"Bearer {other.json()['data']['access_token']}"}
    assert (await client.post(f"/api/v1/rides/{rid}/confirm", headers=h)).status_code == 404


async def test_a_request_never_locks_other_riders_rides(client, at, rider, tomorrow, firebase_token):
    """Regression: listing rides with a later clock must lock only the caller's rides, not everyone's."""
    _, rid = tomorrow
    r = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": firebase_token()})
    other = {"Authorization": f"Bearer {r.json()['data']['access_token']}"}
    at(datetime(2026, 12, 20, 5, 0, tzinfo=UTC))  # long after rider's deadline
    await client.get("/api/v1/rides", headers=other)
    at(datetime(2026, 12, 7, 5, 0, tzinfo=UTC))   # back to Monday morning
    rides = (await client.get("/api/v1/rides", headers=rider)).json()["data"]
    assert next(x for x in rides if x["id"] == rid)["status"] == "scheduled"
