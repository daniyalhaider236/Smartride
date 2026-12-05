from datetime import UTC, date, datetime

import pytest

from app.api.deps import get_now

# Monday 2026-12-07, 10:00 PKT (05:00 UTC)
MON_MORNING = datetime(2026, 12, 7, 5, 0, tzinfo=UTC)
LIBERTY = {"point": {"lat": 31.5104, "lng": 74.3436}, "label": "Liberty Market"}
COMSATS = {"point": {"lat": 31.4005, "lng": 74.2101}, "label": "COMSATS Lahore"}


def commute(**over):
    body = {"pickup": LIBERTY, "dropoff": COMSATS, "weekdays": ["mon", "tue", "wed", "thu", "fri"],
            "outbound_time": "07:30", "return_time": "16:00", "start_date": "2026-12-07"}
    body.update(over)
    return body


@pytest.fixture
def at(client):
    """Set the server clock: at(datetime)."""
    app = client._transport.app

    def set_now(when: datetime):
        app.dependency_overrides[get_now] = lambda: when
    set_now(MON_MORNING)
    return set_now


@pytest.fixture
async def rider(client, firebase_token):
    r = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": firebase_token()})
    return {"Authorization": f"Bearer {r.json()['data']['access_token']}"}


async def test_create_commute_round_trips_and_generates_rides(client, at, rider):
    r = await client.post("/api/v1/commutes", json=commute(), headers=rider)
    assert r.status_code == 201, r.text
    c = r.json()["data"]
    assert c["status"] == "active" and c["weekdays"] == ["mon", "tue", "wed", "thu", "fri"]
    assert c["pickup"]["point"] == LIBERTY["point"] and c["pickup"]["label"] == "Liberty Market"
    assert c["outbound_time"] == "07:30" and c["return_time"] == "16:00"

    rides = (await client.get("/api/v1/rides", headers=rider)).json()["data"]
    # today (locked since Sunday 22:00, so confirmed) and tomorrow (open), two legs each
    assert [(x["service_date"], x["leg"], x["status"]) for x in rides] == [
        ("2026-12-07", "outbound", "confirmed"), ("2026-12-07", "return", "confirmed"),
        ("2026-12-08", "outbound", "scheduled"), ("2026-12-08", "return", "scheduled")]
    assert rides[2]["confirm_deadline"] == "2026-12-07T17:00:00Z"
    assert rides[2]["pickup_time"] == "07:30" and rides[3]["pickup_time"] == "16:00"


async def test_ride_generation_is_idempotent(client, at, rider):
    await client.post("/api/v1/commutes", json=commute(), headers=rider)
    a = (await client.get("/api/v1/rides?from=2026-12-07&to=2026-12-14", headers=rider)).json()["data"]
    b = (await client.get("/api/v1/rides?from=2026-12-07&to=2026-12-14", headers=rider)).json()["data"]
    assert [x["id"] for x in a] == [x["id"] for x in b]
    assert len(a) == 2 * 6  # Mon-Fri this week plus next Monday, two legs


async def test_silence_means_confirmed_after_22_pkt(client, at, rider):
    await client.post("/api/v1/commutes", json=commute(return_time=None), headers=rider)
    at(datetime(2026, 12, 7, 17, 0, tzinfo=UTC))  # Monday 22:00 PKT
    rides = (await client.get("/api/v1/rides?from=2026-12-08&to=2026-12-08", headers=rider)).json()["data"]
    assert [x["status"] for x in rides] == ["confirmed"]


@pytest.mark.parametrize("over,code", [
    ({"dropoff": {"point": {"lat": 33.68, "lng": 73.04}}}, "OUTSIDE_SERVICE_AREA"),
    ({"dropoff": {"point": {"lat": 31.5105, "lng": 74.3437}}}, "VALIDATION_ERROR"),
    ({"return_time": "07:00"}, "VALIDATION_ERROR"),
    ({"start_date": "2026-12-01"}, "VALIDATION_ERROR"),
    ({"outbound_time": "7:30"}, "VALIDATION_ERROR"),
    ({"weekdays": []}, "VALIDATION_ERROR"),
])
async def test_invalid_commutes_rejected(client, at, rider, over, code):
    r = await client.post("/api/v1/commutes", json=commute(**over), headers=rider)
    assert r.status_code in (409, 422) and r.json()["error"]["code"] == code


async def test_overlapping_commute_conflicts(client, at, rider):
    assert (await client.post("/api/v1/commutes", json=commute(), headers=rider)).status_code == 201
    r = await client.post("/api/v1/commutes", json=commute(weekdays=["fri", "sat"]), headers=rider)
    assert r.status_code == 409 and r.json()["error"]["code"] == "CONFLICT"
    assert (await client.post("/api/v1/commutes", json=commute(weekdays=["sat"]), headers=rider)).status_code == 201


async def test_replace_keeps_locked_rides_and_regenerates_open_ones(client, at, rider):
    cid = (await client.post("/api/v1/commutes", json=commute(), headers=rider)).json()["data"]["id"]
    r = await client.put(f"/api/v1/commutes/{cid}", json=commute(outbound_time="08:15", return_time=None),
                         headers=rider)
    assert r.status_code == 200 and r.json()["data"]["outbound_time"] == "08:15"
    rides = (await client.get("/api/v1/rides", headers=rider)).json()["data"]
    # today's locked rides stay as they were; tomorrow is regenerated with the new time and no return leg
    assert [(x["service_date"], x["leg"], x["pickup_time"]) for x in rides] == [
        ("2026-12-07", "outbound", "07:30"), ("2026-12-07", "return", "16:00"), ("2026-12-08", "outbound", "08:15")]


async def test_cancel_cancels_open_rides_only(client, at, rider):
    cid = (await client.post("/api/v1/commutes", json=commute(), headers=rider)).json()["data"]["id"]
    r = await client.post(f"/api/v1/commutes/{cid}/cancel", headers=rider)
    assert r.json()["data"]["status"] == "cancelled"
    rides = (await client.get("/api/v1/rides", headers=rider)).json()["data"]
    assert [x["status"] for x in rides] == ["confirmed", "confirmed", "cancelled", "cancelled"]
    r = await client.put(f"/api/v1/commutes/{cid}", json=commute(), headers=rider)
    assert r.status_code == 409


async def test_commutes_are_private(client, at, rider, firebase_token):
    cid = (await client.post("/api/v1/commutes", json=commute(), headers=rider)).json()["data"]["id"]
    other = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": firebase_token()})
    h = {"Authorization": f"Bearer {other.json()['data']['access_token']}"}
    assert (await client.get(f"/api/v1/commutes/{cid}", headers=h)).status_code == 404
    assert (await client.get("/api/v1/commutes", headers=h)).json()["data"] == []


async def test_ride_range_limited(client, at, rider):
    r = await client.get("/api/v1/rides?from=2026-12-07&to=2026-12-31", headers=rider)
    assert r.status_code == 422
