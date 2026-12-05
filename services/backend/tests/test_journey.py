"""Golden path, end to end through the API (Task-5.6): login -> role -> commute -> confirm -> 22:00 lock ->
binding match -> track -> complete. Sunday data only, so real (weekday) development data is never touched."""

import uuid

from tests.test_matching import (  # noqa: F401 - the autouse guard keeps these tests off real data
    ON_ROUTE, SAT_LOCKED, SAT_MORNING, SUNDAY, make_driver, make_rider, run, sunday_is_free_of_real_data)

from app.services import simulator


async def test_golden_commute_path(client, firebase_token, at):
    at(SAT_MORNING)
    # 1-3. Log in, pick a role, set a commute (helpers use the real endpoints).
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    me = (await client.get("/api/v1/me", headers=rider)).json()["data"]
    assert me["display_name"] == "Ayesha Khan"

    # 4. Confirm Sunday's morning ride before the 22:00 lock; skip the return leg.
    rides = [r for r in (await client.get("/api/v1/rides", headers=rider)).json()["data"] if r["service_date"] == SUNDAY]
    out = next(r for r in rides if r["leg"] == "outbound")
    ret = next(r for r in rides if r["leg"] == "return")
    assert (await client.post(f"/api/v1/rides/{out['id']}/confirm", headers=rider)).json()["data"]["status"] == "confirmed"
    assert (await client.post(f"/api/v1/rides/{ret['id']}/skip", headers=rider)).json()["data"]["status"] == "skipped"

    # After 22:00 the choice is locked.
    at(SAT_LOCKED)
    assert (await client.post(f"/api/v1/rides/{ret['id']}/confirm", headers=rider)).status_code == 409

    # 5. Binding match after the lock: the confirmed ride gets a seat; the skipped one stays skipped.
    summary = await run(client, driver)
    assert summary["riders_assigned"] == 1
    await run(client, driver, leg="return")
    rides = {r["leg"]: r for r in (await client.get("/api/v1/rides", headers=rider)).json()["data"]
             if r["service_date"] == SUNDAY}
    assert rides["outbound"]["status"] == "assigned" and rides["return"]["status"] == "skipped"
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=rider)).json()["data"][0]
    assert trip["driver"]["first_name"] == "Bilal" and trip["status"] == "planned"

    # 6-7. Track and complete: the simulated driver drives the trip as the demo does.
    async def no_wait(_):
        return None
    r = await client.post(f"/api/v1/dev/trips/{trip['id']}/simulate", headers=rider, json={"duration_s": 10})
    assert r.status_code == 200
    task = simulator._running.get(uuid.UUID(trip["id"]))
    if task:
        task.cancel()
    await simulator.drive(uuid.UUID(trip["id"]), 10, sleep=no_wait)

    done = (await client.get(f"/api/v1/trips/{trip['id']}", headers=rider)).json()["data"]
    assert done["status"] == "completed" and done["members"][0]["status"] == "dropped_off"
    assert (await client.get(f"/api/v1/trips/{trip['id']}/position", headers=rider)).json()["data"] is not None
    rides = {r["leg"]: r for r in (await client.get("/api/v1/rides", headers=rider)).json()["data"]
             if r["service_date"] == SUNDAY}
    assert rides["outbound"]["status"] == "completed"
    driver_view = (await client.get(f"/api/v1/trips/{trip['id']}", headers=driver)).json()["data"]
    assert driver_view["members"][0]["status"] == "dropped_off"
