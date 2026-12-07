"""Matcher integration tests. They run on a Sunday so real (weekday) dev data is never touched."""

from datetime import UTC, datetime

import pytest
from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

from app.core.config import get_settings

SAT_MORNING = datetime(2026, 12, 12, 5, 0, tzinfo=UTC)   # Sat 10:00 PKT, before Sunday's lock
SAT_LOCKED = datetime(2026, 12, 12, 17, 1, tzinfo=UTC)   # Sat 22:01 PKT, Sunday locked
SUNDAY = "2026-12-13"
DHA = {"point": {"lat": 31.4697, "lng": 74.4083}, "label": "DHA"}
COMSATS = {"point": {"lat": 31.4005, "lng": 74.2101}, "label": "COMSATS"}
ON_ROUTE = {"point": {"lat": 31.44894, "lng": 74.34884}, "label": "Walton"}     # 30% along DHA -> COMSATS
NEAR_END = {"point": {"lat": 31.4010, "lng": 74.2120}, "label": "Gate 2"}
LIBERTY = {"point": {"lat": 31.5104, "lng": 74.3436}, "label": "Liberty"}       # ~7 km off the route


@pytest.fixture(autouse=True)
async def sunday_is_free_of_real_data():
    e = create_async_engine(get_settings().database_url.get_secret_value())
    async with e.connect() as c:
        n = (await c.execute(text(
            "SELECT (SELECT count(*) FROM recurring_subscriptions s JOIN users u ON u.id = s.rider_id "
            "WHERE s.status = 'active' AND s.days_mask & 64 <> 0 AND u.firebase_uid NOT LIKE 'pytest-%') + "
            "(SELECT count(*) FROM driver_availability a JOIN users u ON u.id = a.driver_id "
            "WHERE a.days_mask & 64 <> 0 AND u.firebase_uid NOT LIKE 'pytest-%')"))).scalar()
    await e.dispose()
    if n:
        pytest.skip("real accounts use Sundays; matcher tests would touch them")


async def login(client, firebase_token, name):
    r = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": firebase_token()})
    h = {"Authorization": f"Bearer {r.json()['data']['access_token']}"}
    await client.patch("/api/v1/me", json={"display_name": name}, headers=h)
    return h


async def make_driver(client, firebase_token, name, seats, origin=DHA, dest=COMSATS):
    h = await login(client, firebase_token, name)
    await client.put("/api/v1/me/driver-profile",
                     json={"vehicle": {"make_model": "Suzuki Cultus", "colour": "White", "plate": "LEA-1", "seats": 4}},
                     headers=h)
    r = await client.put("/api/v1/driver/availability", headers=h, json={
        "origin": origin, "destination": dest, "weekdays": ["sun"], "seats": seats,
        "outbound_window": {"start": "07:00", "end": "08:30"}, "return_window": {"start": "16:00", "end": "17:30"}})
    assert r.status_code == 200, r.text
    await client.patch("/api/v1/me", json={"active_role": "driver"}, headers=h)
    return h


async def make_rider(client, firebase_token, name, pickup, dropoff=NEAR_END, time="07:45"):
    h = await login(client, firebase_token, name)
    r = await client.post("/api/v1/commutes", headers=h, json={
        "pickup": pickup, "dropoff": dropoff, "weekdays": ["sun"], "outbound_time": time,
        "return_time": "16:30", "start_date": "2026-12-12"})
    assert r.status_code == 201, r.text
    return h


async def run(client, h, leg="outbound"):
    r = await client.post("/api/v1/dev/matching/run", json={"service_date": SUNDAY, "leg": leg}, headers=h)
    assert r.status_code == 200, r.text
    return r.json()["data"]


async def test_on_route_rider_matched_and_seats_respected(client, at, firebase_token):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=1)
    ayesha = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    sara = await make_rider(client, firebase_token, "Sara Ali", ON_ROUTE, time="07:50")
    far = await make_rider(client, firebase_token, "Omar", LIBERTY)

    s = await run(client, driver)
    assert s["engine"] == "deap_ga_v1" and s["trips_created"] == 1 and s["riders_assigned"] == 1
    assert s["riders_unassigned"] == 2  # one seat only; Liberty is off-route. Before the lock they stay open.

    trips = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=driver)).json()["data"]
    assert len(trips) == 1 and trips[0]["leg"] == "outbound" and len(trips[0]["members"]) == 1
    m = trips[0]["members"][0]
    assert m["first_name"] in ("Ayesha", "Sara") and m["order"] == 1 and m["status"] == "waiting"
    assert "phone" not in str(trips)

    winner = ayesha if m["first_name"] == "Ayesha" else sara
    rt = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=winner)).json()["data"][0]
    assert rt["driver"]["first_name"] == "Bilal" and rt["driver"]["vehicle"]["plate"] == "LEA-1"
    assert rt["co_rider_count"] == 0 and len(rt["members"]) == 1
    rides = (await client.get(f"/api/v1/rides?from={SUNDAY}&to={SUNDAY}", headers=winner)).json()["data"]
    assert rides[0]["status"] == "assigned" and rides[0]["trip_id"] == rt["id"]
    assert (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=far)).json()["data"] == []
    assert (await client.get(f"/api/v1/trips/{rt['id']}", headers=far)).status_code == 403

    # Re-running is idempotent: no new trip, nobody moved, seat cap still holds.
    again = await run(client, driver)
    assert again["trips_created"] == 0 and again["riders_assigned"] == 0


async def test_binding_run_after_lock_marks_unassigned_and_orders_pickups(client, at, firebase_token):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Hamza", seats=3)
    near = await make_rider(client, firebase_token, "Zainab", {"point": {"lat": 31.4600, "lng": 74.3800}})
    mid = await make_rider(client, firebase_token, "Usman", ON_ROUTE)
    far = await make_rider(client, firebase_token, "Omar", LIBERTY)
    at(SAT_LOCKED)
    s = await run(client, driver)
    assert s["riders_assigned"] == 2 and s["riders_unassigned"] == 1
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=driver)).json()["data"][0]
    assert [x["first_name"] for x in trip["members"]] == ["Zainab", "Usman"]  # order along the route
    assert [x["order"] for x in trip["members"]] == [1, 2]
    rides = (await client.get(f"/api/v1/rides?from={SUNDAY}&to={SUNDAY}", headers=far)).json()["data"]
    assert rides[0]["status"] == "unassigned"
    assert near and mid


async def test_skipped_rider_and_wrong_direction_not_matched(client, at, firebase_token):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Ali", seats=2)
    skipper = await make_rider(client, firebase_token, "Hina", ON_ROUTE)
    backwards = await make_rider(client, firebase_token, "Fahad", NEAR_END, dropoff=ON_ROUTE)
    ride = (await client.get(f"/api/v1/rides?from={SUNDAY}&to={SUNDAY}", headers=skipper)).json()["data"][0]
    await client.post(f"/api/v1/rides/{ride['id']}/skip", headers=skipper)
    s = await run(client, driver)
    assert s["riders_assigned"] == 0
    assert backwards


async def test_return_leg_uses_reversed_route(client, at, firebase_token):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Saad", seats=2)
    await make_rider(client, firebase_token, "Maryam", ON_ROUTE)  # outbound ON_ROUTE -> NEAR_END
    # Return leg goes NEAR_END -> ON_ROUTE, which matches the reversed route COMSATS -> DHA at 16:30.
    s = await run(client, driver, leg="return")
    assert s["riders_assigned"] == 1
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=driver)).json()["data"][0]
    assert trip["leg"] == "return"
    m = trip["members"][0]
    assert m["pickup"]["label"] == "Gate 2" and m["dropoff"]["label"] == "Walton"


async def test_past_date_rejected(client, at, firebase_token):
    at(SAT_MORNING)
    h = await login(client, firebase_token, "X")
    r = await client.post("/api/v1/dev/matching/run", json={"service_date": "2026-12-01"}, headers=h)
    assert r.status_code == 422


async def test_ga_plans_and_a_ga_failure_falls_back_to_the_baseline(client, at, firebase_token, monkeypatch):
    """Task-5.1/3.7: the GA plans the run; if it raises, the greedy baseline plans and the run is logged SEV-2."""
    from sqlalchemy import text as sql
    from sqlalchemy.ext.asyncio import create_async_engine

    from app.core.config import get_settings
    from app.domain.matching import ga

    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    s = await run(client, driver)
    assert s["engine"] == "deap_ga_v1" and s["legs"]["outbound"]["generations"] == 0  # one rider: solved exactly

    def boom(*a, **k):
        raise RuntimeError("optimiser crashed")

    monkeypatch.setattr(ga, "optimise", boom)
    await make_rider(client, firebase_token, "Sara Ali", ON_ROUTE, time="07:50")
    s = await run(client, driver)
    assert s["engine"] == "greedy_baseline" and s["legs"]["outbound"] == {"engine": "greedy_baseline", "fallback": True, "reason": "error"}
    assert s["riders_assigned"] == 1  # the second rider still gets the remaining seat
    engine = create_async_engine(get_settings().database_url.get_secret_value())
    async with engine.connect() as conn:
        sev = (await conn.execute(sql("SELECT severity FROM job_runs WHERE summary->>'engine' = 'greedy_baseline' "
                                      "ORDER BY started_at DESC LIMIT 1"))).scalar_one()
    await engine.dispose()
    assert sev == "SEV-2"
