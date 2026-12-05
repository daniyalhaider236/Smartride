"""Trip progress, live positions and the simulated driver (Task-3.11, ADR-0010 proposal). Sunday data only."""

import uuid
from datetime import UTC, datetime, timedelta

from tests.test_matching import (  # noqa: F401 - the autouse guard keeps these tests off real data
    ON_ROUTE, SAT_MORNING, SUNDAY, login, make_driver, make_rider, run, sunday_is_free_of_real_data)

from app.services import simulator


async def matched_trip(client, firebase_token, at):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    await run(client, driver)
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=driver)).json()["data"][0]
    return driver, rider, trip


def sample(seq, lat=31.45, lng=74.35, t=None):
    return {"seq": seq, "event_time": (t or SAT_MORNING).isoformat(), "lat": lat, "lng": lng, "speed_mps": 8.0}


async def test_driver_runs_trip_and_rider_follows(client, firebase_token, at):
    driver, rider, trip = await matched_trip(client, firebase_token, at)
    base, member = f"/api/v1/trips/{trip['id']}", trip["members"][0]["id"]

    assert (await client.post(f"{base}/start", headers=rider)).status_code == 403
    r = await client.post(f"{base}/locations", headers=driver, json={"device_id": "d1", "samples": [sample(1)]})
    assert r.status_code == 409  # not started yet

    r = await client.post(f"{base}/start", headers=driver)
    assert r.status_code == 200 and r.json()["data"]["status"] == "in_progress"
    assert (await client.post(f"{base}/start", headers=driver)).status_code == 409

    assert (await client.get(f"{base}/position", headers=rider)).json()["data"] is None
    later = SAT_MORNING + timedelta(seconds=30)
    r = await client.post(f"{base}/locations", headers=driver, json={"device_id": "d1", "samples": [
        sample(1), sample(2, 31.46, 74.36, later), sample(2), sample(3, t=SAT_MORNING + timedelta(hours=1))]})
    assert r.json()["data"] == {"accepted": 2, "duplicates": 1, "rejected": 1}
    # A late sample with an older fix time must not move the live position backwards.
    await client.post(f"{base}/locations", headers=driver, json={"device_id": "d1", "samples": [sample(0)]})
    pos = (await client.get(f"{base}/position", headers=rider)).json()["data"]
    assert pos["lat"] == 31.46 and pos["lng"] == 74.36
    rider_post = await client.post(f"{base}/locations", headers=rider, json={"device_id": "x", "samples": [sample(9)]})
    assert rider_post.status_code == 403

    assert (await client.post(f"{base}/members/{member}/dropped_off", headers=driver)).status_code == 409
    assert (await client.post(f"{base}/members/{member}/arrived", headers=driver)).status_code == 200
    r = await client.post(f"{base}/members/{member}/onboard", headers=driver)
    assert r.json()["data"]["members"][0]["status"] == "onboard"
    rides = (await client.get("/api/v1/rides", headers=rider)).json()["data"]
    assert [x["status"] for x in rides if x["trip_id"] == trip["id"]] == ["in_progress"]

    assert (await client.post(f"{base}/complete", headers=driver)).status_code == 409  # rider still on board
    await client.post(f"{base}/members/{member}/dropped_off", headers=driver)
    r = await client.post(f"{base}/complete", headers=driver)
    assert r.json()["data"]["status"] == "completed" and r.json()["data"]["completed_at"]
    seen = (await client.get(base, headers=rider)).json()["data"]
    assert seen["status"] == "completed" and seen["members"][0]["status"] == "dropped_off"
    rides = (await client.get("/api/v1/rides", headers=rider)).json()["data"]
    assert [x["status"] for x in rides if x["trip_id"] == trip["id"]] == ["completed"]


async def test_completing_marks_waiting_riders_no_show(client, firebase_token, at):
    driver, rider, trip = await matched_trip(client, firebase_token, at)
    base = f"/api/v1/trips/{trip['id']}"
    await client.post(f"{base}/start", headers=driver)
    r = await client.post(f"{base}/complete", headers=driver)
    assert r.json()["data"]["members"][0]["status"] == "no_show"
    rides = (await client.get("/api/v1/rides", headers=rider)).json()["data"]
    assert [x["status"] for x in rides if x["trip_id"] == trip["id"]] == ["cancelled"]


async def test_outsiders_cannot_see_position(client, firebase_token, at):
    _, _, trip = await matched_trip(client, firebase_token, at)
    stranger = await login(client, firebase_token, "Omar")
    assert (await client.get(f"/api/v1/trips/{trip['id']}/position", headers=stranger)).status_code == 403
    assert (await client.get(f"/api/v1/trips/{uuid.uuid4()}/position", headers=stranger)).status_code == 404


async def test_simulated_driver_completes_the_trip(client, firebase_token, at):
    driver, rider, trip = await matched_trip(client, firebase_token, at)
    trip_id = uuid.UUID(trip["id"])
    await client.post(f"/api/v1/trips/{trip['id']}/start", headers=driver)  # a started trip is reset first
    r = await client.post(f"/api/v1/dev/trips/{trip['id']}/simulate", headers=rider, json={"duration_s": 10})
    assert r.status_code == 200 and r.json()["data"]["status"] == "planned"
    task = simulator._running.get(trip_id)
    if task:  # let the background run finish instead of racing it
        task.cancel()

    async def no_wait(_):
        return None
    await simulator.drive(trip_id, 10, sleep=no_wait)
    seen = (await client.get(f"/api/v1/trips/{trip['id']}", headers=rider)).json()["data"]
    assert seen["status"] == "completed" and seen["members"][0]["status"] == "dropped_off"
    pos = (await client.get(f"/api/v1/trips/{trip['id']}/position", headers=rider)).json()["data"]
    assert pos is not None and datetime.fromisoformat(pos["event_time"]) <= datetime.now(UTC)
