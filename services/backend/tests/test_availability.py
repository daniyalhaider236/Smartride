import pytest

URL = "/api/v1/driver/availability"
DHA = {"point": {"lat": 31.4697, "lng": 74.4083}, "label": "DHA Phase 5"}
COMSATS = {"point": {"lat": 31.4005, "lng": 74.2101}, "label": "COMSATS Lahore"}


def avail(**over):
    body = {"origin": DHA, "destination": COMSATS, "weekdays": ["mon", "wed", "fri"],
            "outbound_window": {"start": "07:00", "end": "08:30"},
            "return_window": {"start": "15:30", "end": "17:00"}, "seats": 3}
    body.update(over)
    return body


@pytest.fixture
async def user(client, firebase_token):
    r = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": firebase_token()})
    return {"Authorization": f"Bearer {r.json()['data']['access_token']}"}


@pytest.fixture
async def driver(client, user):
    r = await client.put("/api/v1/me/driver-profile",
                         json={"vehicle": {"make_model": "Honda City", "plate": "LEB-77", "seats": 3}}, headers=user)
    assert r.status_code == 200
    return user


async def test_requires_driver_profile(client, user):
    r = await client.put(URL, json=avail(), headers=user)
    assert r.status_code == 403 and r.json()["error"]["code"] == "DRIVER_PROFILE_REQUIRED"
    assert (await client.get(URL, headers=user)).status_code == 403


async def test_set_get_and_update(client, driver):
    assert (await client.get(URL, headers=driver)).status_code == 404
    r = await client.put(URL, json=avail(), headers=driver)
    assert r.status_code == 200, r.text
    a = r.json()["data"]
    assert a["origin"] == DHA and a["weekdays"] == ["mon", "wed", "fri"] and a["is_active"] is True
    assert a["outbound_window"] == {"start": "07:00", "end": "08:30"} and a["seats"] == 3
    r = await client.put(URL, json=avail(return_window=None, seats=2, is_active=False), headers=driver)
    b = r.json()["data"]
    assert b["id"] == a["id"] and b["return_window"] is None and b["seats"] == 2 and b["is_active"] is False
    assert (await client.get(URL, headers=driver)).json()["data"] == b


@pytest.mark.parametrize("over,field", [
    ({"seats": 4}, "seats"),
    ({"outbound_window": {"start": "09:00", "end": "08:00"}}, "outbound_window"),
    ({"return_window": {"start": "08:00", "end": "09:00"}}, "return_window"),
    ({"destination": {"point": {"lat": 31.4698, "lng": 74.4084}}}, "destination"),
])
async def test_validation(client, driver, over, field):
    r = await client.put(URL, json=avail(**over), headers=driver)
    err = r.json()["error"]
    assert r.status_code == 422 and err["code"] == "VALIDATION_ERROR"
    assert field in [f["field"] for f in err["details"]["fields"]]


async def test_outside_lahore(client, driver):
    r = await client.put(URL, json=avail(origin={"point": {"lat": 33.68, "lng": 73.04}}), headers=driver)
    assert r.json()["error"]["code"] == "OUTSIDE_SERVICE_AREA"
