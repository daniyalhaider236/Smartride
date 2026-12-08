"""Dispatcher console (Task-4.8; FR13-01..03, UC13, TC-13 steps 1-4)."""

import random
import uuid
import pytest
from sqlalchemy import select, text
from sqlalchemy.exc import DBAPIError

from tests.test_anomalies import samples, upload
from tests.test_matching import sunday_is_free_of_real_data  # noqa: F401
from tests.test_tracking import matched_trip

from app.core.db import get_sessionmaker
from app.db.models import Outbox, SensitiveAccessLog, StaffUser
from app.domain.auth import staff as staff_auth

PASSWORD = "correct horse battery"  # test-only staff password


async def make_staff(role: str) -> str:
    email = f"pytest-{uuid.uuid4().hex[:8]}@smartride.test"
    async with get_sessionmaker()() as s:
        s.add(StaffUser(id=uuid.uuid4(), email=email, display_name=f"Test {role}", role=role,
                        password_hash=staff_auth.hash_password(PASSWORD)))
        await s.commit()
    return email


async def console(client, role: str):
    """Log in as a new staff member; the client keeps the cookie."""
    email = await make_staff(role)
    r = await client.post("/api/v1/admin/auth/login", json={"email": email, "password": PASSWORD})
    assert r.status_code == 200, r.text
    return r


async def sos(client, firebase_token):
    phone = f"+92398{random.randint(0, 9_999_999):07d}"
    r = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": firebase_token(phone)})
    h = {"Authorization": f"Bearer {r.json()['data']['access_token']}"}
    await client.patch("/api/v1/me", json={"display_name": "Ayesha Khan"}, headers=h)
    alert = (await client.post("/api/v1/safety/sos", headers=h, json={"client_event_id": f"sos-{uuid.uuid4()}",
                                                                       "lat": 31.45, "lng": 74.35})).json()["data"]
    return alert["id"], phone, h


async def test_login_sets_a_strict_http_only_cookie_and_wrong_passwords_lock(client):
    r = await console(client, "dispatcher")
    cookie = r.headers["set-cookie"].lower()
    assert "sr_staff=" in cookie and "httponly" in cookie and "samesite=strict" in cookie
    assert (await client.get("/api/v1/admin/me")).json()["data"]["role"] == "dispatcher"

    email = await make_staff("dispatcher")
    for _ in range(5):
        r = await client.post("/api/v1/admin/auth/login", json={"email": email, "password": "wrong password"})
        assert r.status_code == 401
    r = await client.post("/api/v1/admin/auth/login", json={"email": email, "password": PASSWORD})
    assert r.status_code == 401  # locked for 15 minutes even with the right password
    assert r.json()["error"]["message"].startswith("Email or password is not correct")


async def test_app_tokens_and_staff_tokens_do_not_cross(client, firebase_token):
    _, _, rider = await sos(client, firebase_token)
    client.cookies.clear()
    assert (await client.get("/api/v1/admin/alerts", headers=rider)).status_code == 401
    staff_token = staff_auth.new_staff_token(uuid.uuid4(), "super_admin", "x" * 32)
    assert (await client.get("/api/v1/me", headers={"Authorization": f"Bearer {staff_token}"})).status_code == 401


async def test_alert_moves_forward_only_and_resolving_tells_the_rider(client, firebase_token):
    alert_id, _, rider = await sos(client, firebase_token)
    await console(client, "dispatcher")
    queue = (await client.get("/api/v1/admin/alerts")).json()["data"]
    assert any(a["id"] == alert_id and a["status"] == "NEW" for a in queue)

    base = f"/api/v1/admin/alerts/{alert_id}/transition"
    assert (await client.post(base, json={"to": "INVESTIGATING"})).status_code == 409  # cannot skip
    assert (await client.post(base, json={"to": "ACKNOWLEDGED"})).json()["data"]["status"] == "ACKNOWLEDGED"
    assert (await client.post(base, json={"to": "INVESTIGATING"})).json()["data"]["status"] == "INVESTIGATING"
    assert (await client.post(base, json={"to": "RESOLVED"})).status_code == 422  # a note is required
    done = (await client.post(base, json={"to": "RESOLVED", "note": "Called the rider; she is safe."})).json()["data"]
    assert done["status"] == "RESOLVED"
    assert [h["to"] for h in done["history"]] == ["ACKNOWLEDGED", "INVESTIGATING", "RESOLVED"]
    assert done["history"][-1]["note"] == "Called the rider; she is safe."
    assert (await client.post(base, json={"to": "RESOLVED", "note": "again"})).status_code == 409
    async with get_sessionmaker()() as s:
        notice = (await s.execute(select(Outbox).where(Outbox.dedup_key.like(f"resolved:{alert_id}:%")))).scalars().all()
    assert len(notice) == 1 and notice[0].title == "Your safety alert was reviewed"


async def test_phone_reveal_is_audited_and_refused_to_dispatchers(client, firebase_token):
    alert_id, phone, _ = await sos(client, firebase_token)
    await console(client, "dispatcher")
    r = await client.post(f"/api/v1/admin/alerts/{alert_id}/reveal-phone", json={"reason": "call back"})
    assert r.status_code == 403 and r.json()["error"]["code"] == "FORBIDDEN"  # TC-13 step 4

    client.cookies.clear()
    await console(client, "safety_officer")
    r = await client.post(f"/api/v1/admin/alerts/{alert_id}/reveal-phone", json={"reason": "Call back after SOS"})
    assert r.status_code == 200 and r.json()["data"]["phone_e164"] == phone
    async with get_sessionmaker()() as s:
        log = (await s.execute(select(SensitiveAccessLog).where(
            SensitiveAccessLog.safety_event_id == uuid.UUID(alert_id)))).scalars().all()
        assert [(x.resource_type, x.access_reason) for x in log] == [("PHONE_NUMBER", "Call back after SOS")]
        with pytest.raises(DBAPIError, match="append-only"):  # DDR-0001: no UPDATE or DELETE, ever
            await s.execute(text("DELETE FROM sensitive_access_log WHERE id = :i"), {"i": log[0].id})
        await s.rollback()


async def test_fleet_shows_trips_in_progress_with_their_position(client, firebase_token, at):
    driver, _, trip = await matched_trip(client, firebase_token, at)
    assert (await client.post(f"/api/v1/trips/{trip['id']}/start", headers=driver)).status_code == 200
    await upload(client, driver, trip["id"], samples(1, [0] * 3, 0))
    await console(client, "dispatcher")
    r = await client.get("/api/v1/admin/fleet")
    assert r.status_code == 200, r.text
    fleet = r.json()["data"]
    mine = next(f for f in fleet if f["trip_id"] == trip["id"])
    assert mine["driver"] == "Bilal" and mine["position"]["lat"] > 31 and mine["riders"] == 1
