async def _login(client, token):
    r = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": token, "device_id": "d1"})
    assert r.status_code == 200, r.text
    return r.json()["data"]


def _auth(data):
    return {"Authorization": f"Bearer {data['access_token']}"}


async def test_exchange_creates_new_rider(client, firebase_token):
    data = await _login(client, firebase_token())
    u = data["user"]
    assert u["roles"] == ["rider"] and u["active_role"] == "rider"
    assert u["is_new"] is True and u["phone_verified"] is True and u["has_driver_profile"] is False
    assert data["token_type"] == "bearer" and data["access_expires_in"] == 900


async def test_same_firebase_user_logs_in_to_same_account(client, firebase_token):
    token = firebase_token()
    a = await _login(client, token)
    b = await _login(client, token)
    assert a["user"]["id"] == b["user"]["id"]


async def test_invalid_firebase_token_rejected(client):
    r = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": "forged-token-value"})
    assert r.status_code == 401 and r.json()["error"]["code"] == "INVALID_FIREBASE_TOKEN"


async def test_me_requires_token(client):
    r = await client.get("/api/v1/me")
    assert r.status_code == 401 and r.json()["error"]["code"] == "UNAUTHENTICATED"
    r = await client.get("/api/v1/me", headers={"Authorization": "Bearer not.a.jwt"})
    assert r.status_code == 401


async def test_set_name_and_driver_switch_rules(client, firebase_token):
    data = await _login(client, firebase_token())
    h = _auth(data)
    r = await client.patch("/api/v1/me", json={"display_name": "Ayesha"}, headers=h)
    assert r.json()["data"]["is_new"] is False
    r = await client.patch("/api/v1/me", json={"active_role": "driver"}, headers=h)
    assert r.status_code == 403 and r.json()["error"]["code"] == "DRIVER_PROFILE_REQUIRED"
    r = await client.put("/api/v1/me/driver-profile",
                         json={"vehicle": {"make_model": "Suzuki Cultus", "plate": "lea-1234", "seats": 3}}, headers=h)
    assert r.status_code == 200 and r.json()["data"]["vehicle"]["plate"] == "LEA-1234"
    r = await client.patch("/api/v1/me", json={"active_role": "driver"}, headers=h)
    me = r.json()["data"]
    assert me["active_role"] == "driver" and set(me["roles"]) == {"rider", "driver"} and me["has_driver_profile"]


async def test_vehicle_seats_validated(client, firebase_token):
    h = _auth(await _login(client, firebase_token()))
    r = await client.put("/api/v1/me/driver-profile", json={"vehicle": {"make_model": "Van", "plate": "AB-1", "seats": 9}}, headers=h)
    assert r.status_code == 422 and r.json()["error"]["code"] == "VALIDATION_ERROR"


async def test_refresh_rotates_and_reuse_revokes_all(client, firebase_token):
    first = await _login(client, firebase_token())
    r = await client.post("/api/v1/auth/refresh", json={"refresh_token": first["refresh_token"]})
    assert r.status_code == 200
    second = r.json()["data"]
    assert second["refresh_token"] != first["refresh_token"]
    # Reusing the old token is treated as theft: rejected, and the new one dies too.
    r = await client.post("/api/v1/auth/refresh", json={"refresh_token": first["refresh_token"]})
    assert r.status_code == 401
    r = await client.post("/api/v1/auth/refresh", json={"refresh_token": second["refresh_token"]})
    assert r.status_code == 401


async def test_logout_revokes_refresh(client, firebase_token):
    data = await _login(client, firebase_token())
    r = await client.post("/api/v1/auth/logout", json={"refresh_token": data["refresh_token"]}, headers=_auth(data))
    assert r.status_code == 200
    r = await client.post("/api/v1/auth/refresh", json={"refresh_token": data["refresh_token"]})
    assert r.status_code == 401
