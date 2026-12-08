"""Per-day commute and driver schedules (Task-3.12, FR03): each weekday its own times, or off."""

import pytest

from tests.test_matching import (
    COMSATS, DHA, NEAR_END, ON_ROUTE, SAT_MORNING, SUNDAY, login, run, sunday_is_free_of_real_data,  # noqa: F401
)

LIBERTY = {"point": {"lat": 31.5104, "lng": 74.3436}, "label": "Liberty Market"}
SCHEDULE = [{"day": "mon", "outbound_time": "08:00", "return_time": "14:00"},
            {"day": "tue", "outbound_time": "11:00"},
            {"day": "thu", "outbound_time": "09:30", "return_time": "17:00"}]


def commute(**over):
    body = {"pickup": LIBERTY, "dropoff": COMSATS, "schedule": SCHEDULE, "start_date": "2026-12-07"}
    body.update(over)
    return body


async def test_rides_follow_each_days_own_times(client, at, rider):
    r = await client.post("/api/v1/commutes", json=commute(), headers=rider)
    assert r.status_code == 201, r.text
    c = r.json()["data"]
    assert c["weekdays"] == ["mon", "tue", "thu"] and c["outbound_time"] == "08:00"
    assert c["schedule"] == [
        {"day": "mon", "outbound_time": "08:00", "return_time": "14:00"},
        {"day": "tue", "outbound_time": "11:00", "return_time": None},
        {"day": "thu", "outbound_time": "09:30", "return_time": "17:00"}]

    rides = (await client.get("/api/v1/rides?from=2026-12-07&to=2026-12-10", headers=rider)).json()["data"]
    # Monday two legs, Tuesday outbound only at its own time, Wednesday off, Thursday its own times.
    assert [(x["service_date"], x["leg"], x["pickup_time"]) for x in rides] == [
        ("2026-12-07", "outbound", "08:00"), ("2026-12-07", "return", "14:00"),
        ("2026-12-08", "outbound", "11:00"),
        ("2026-12-10", "outbound", "09:30"), ("2026-12-10", "return", "17:00")]

    # Back to the same times every day: the per-day rows go and open rides are regenerated.
    r = await client.put(f"/api/v1/commutes/{c['id']}", headers=rider, json={
        "pickup": LIBERTY, "dropoff": COMSATS, "weekdays": ["tue", "wed"], "outbound_time": "07:15",
        "start_date": "2026-12-07"})
    assert r.status_code == 200, r.text
    assert r.json()["data"]["schedule"] == [{"day": "tue", "outbound_time": "07:15", "return_time": None},
                                            {"day": "wed", "outbound_time": "07:15", "return_time": None}]
    rides = (await client.get("/api/v1/rides?from=2026-12-08&to=2026-12-09", headers=rider)).json()["data"]
    assert [(x["service_date"], x["pickup_time"]) for x in rides] == [("2026-12-08", "07:15"),
                                                                      ("2026-12-09", "07:15")]


@pytest.mark.parametrize("over", [
    {"weekdays": ["mon"]},  # both forms at once
    {"schedule": [{"day": "mon", "outbound_time": "08:00"}, {"day": "mon", "outbound_time": "09:00"}]},
    {"schedule": [{"day": "fri", "outbound_time": "15:00", "return_time": "09:00"}]},
    {"schedule": None},  # neither form
])
async def test_invalid_schedules_rejected(client, at, rider, over):
    r = await client.post("/api/v1/commutes", json=commute(**over), headers=rider)
    assert r.status_code == 422, r.text


async def test_driver_schedule_round_trips_and_validates(client, firebase_token):
    h = await login(client, firebase_token, "Kamran")
    await client.put("/api/v1/me/driver-profile",
                     json={"vehicle": {"make_model": "Honda City", "colour": "Grey", "plate": "LEB-2", "seats": 4}},
                     headers=h)
    days = [{"day": "mon", "outbound_window": {"start": "07:00", "end": "08:00"},
             "return_window": {"start": "13:00", "end": "14:00"}},
            {"day": "wed", "outbound_window": {"start": "10:00", "end": "11:00"}}]
    body = {"origin": DHA, "destination": COMSATS, "seats": 3, "schedule": days}
    r = await client.put("/api/v1/driver/availability", headers=h, json=body)
    assert r.status_code == 200, r.text
    a = r.json()["data"]
    assert a["weekdays"] == ["mon", "wed"] and a["outbound_window"] == {"start": "07:00", "end": "08:00"}
    assert a["schedule"][1] == {"day": "wed", "outbound_window": {"start": "10:00", "end": "11:00"},
                                "return_window": None}
    assert (await client.get("/api/v1/driver/availability", headers=h)).json()["data"]["schedule"] == a["schedule"]

    bad = {**body, "schedule": [{"day": "fri", "outbound_window": {"start": "09:00", "end": "08:00"}}]}
    assert (await client.put("/api/v1/driver/availability", headers=h, json=bad)).status_code == 422
    both = {**body, "outbound_window": {"start": "07:00", "end": "08:00"}}
    assert (await client.put("/api/v1/driver/availability", headers=h, json=both)).status_code == 422


async def test_matching_uses_the_days_own_windows(client, at, firebase_token):
    at(SAT_MORNING)
    driver = await login(client, firebase_token, "Faisal")
    await client.put("/api/v1/me/driver-profile",
                     json={"vehicle": {"make_model": "Suzuki Cultus", "colour": "White", "plate": "LEA-9", "seats": 4}},
                     headers=driver)
    # Monday mornings early, Sunday late morning: only the Sunday window applies to a Sunday ride.
    r = await client.put("/api/v1/driver/availability", headers=driver, json={
        "origin": DHA, "destination": COMSATS, "seats": 3, "schedule": [
            {"day": "mon", "outbound_window": {"start": "07:00", "end": "08:30"}},
            {"day": "sun", "outbound_window": {"start": "10:30", "end": "11:30"}}]})
    assert r.status_code == 200, r.text
    await client.patch("/api/v1/me", json={"active_role": "driver"}, headers=driver)

    late = await login(client, firebase_token, "Hira")
    r = await client.post("/api/v1/commutes", headers=late, json={
        "pickup": ON_ROUTE, "dropoff": NEAR_END, "start_date": "2026-12-12",
        "schedule": [{"day": "sun", "outbound_time": "11:00"}]})
    assert r.status_code == 201, r.text
    early = await login(client, firebase_token, "Asad")
    r = await client.post("/api/v1/commutes", headers=early, json={
        "pickup": ON_ROUTE, "dropoff": NEAR_END, "start_date": "2026-12-12",
        "weekdays": ["sun"], "outbound_time": "07:45"})
    assert r.status_code == 201, r.text

    s = await run(client, driver)
    assert s["riders_assigned"] == 1 and s["riders_unassigned"] == 1
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=driver)).json()["data"][0]
    assert [m["first_name"] for m in trip["members"]] == ["Hira"]
