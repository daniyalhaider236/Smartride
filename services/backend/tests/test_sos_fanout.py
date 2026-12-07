"""Dual-vector SOS (Task-3.5; FR12-02/03, UC12, TC-12 steps 2, 3 and 5). Relay and escalation are scoped to this
test's own users, with fake push and SMS providers."""

import random
import uuid
from datetime import UTC, datetime, timedelta

from sqlalchemy import select, text

from tests.test_anomalies import samples, upload
from tests.test_matching import SAT_MORNING, sunday_is_free_of_real_data  # noqa: F401
from tests.test_relay import FakePush, me
from tests.test_tracking import matched_trip

from app.core.db import get_sessionmaker
from app.db.models import Outbox
from app.services import relay, safety


class FakeSms:
    def __init__(self):
        self.sent = []

    async def send_sms(self, phone, text):
        self.sent.append((phone, text))


def phone():
    return f"+92399{random.randint(0, 9_999_999):07d}"


async def login_with(client, firebase_token, number, name):
    r = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": firebase_token(number)})
    h = {"Authorization": f"Bearer {r.json()['data']['access_token']}"}
    await client.patch("/api/v1/me", json={"display_name": name}, headers=h)
    return h


async def outbox_for_alert(event_id):
    async with get_sessionmaker()() as s:
        return (await s.execute(select(Outbox).where(Outbox.dedup_key.like(f"sos:{event_id}:%"))
                                .order_by(Outbox.channel, Outbox.phone))).scalars().all()


async def test_contacts_are_validated_and_replaced_as_a_list(client, firebase_token):
    h = await login_with(client, firebase_token, phone(), "Ayesha Khan")
    a, b = phone(), phone()
    r = await client.put("/api/v1/me/emergency-contacts", headers=h,
                         json={"contacts": [{"name": "Ammi", "phone_e164": a}, {"name": "Bilal", "phone_e164": b}]})
    assert r.status_code == 200 and [c["name"] for c in r.json()["data"]] == ["Ammi", "Bilal"]
    assert (await client.get("/api/v1/me/emergency-contacts", headers=h)).json()["data"][1]["phone_e164"] == b
    for bad in ([{"name": "x", "phone_e164": "03001234567"}],                       # not in full
                [{"name": "x", "phone_e164": a}, {"name": "y", "phone_e164": a}],   # same number twice
                [{"name": str(i), "phone_e164": phone()} for i in range(4)]):       # more than 3
        assert (await client.put("/api/v1/me/emergency-contacts", headers=h, json={"contacts": bad})).status_code == 422


async def test_sos_queues_push_and_texts_with_the_live_link_then_relays_them(client, firebase_token, at):
    at(SAT_MORNING)
    friend_phone, mum_phone = phone(), phone()
    friend = await login_with(client, firebase_token, friend_phone, "Sara Ali")  # also a SmartRide user
    rider = await login_with(client, firebase_token, phone(), "Ayesha Khan")
    await client.put("/api/v1/me/emergency-contacts", headers=rider, json={"contacts": [
        {"name": "Ammi", "phone_e164": mum_phone}, {"name": "Sara", "phone_e164": friend_phone}]})
    await client.put("/api/v1/me/push-token", headers=friend, json={"device_id": "f1", "token": "friend-tok"})
    alert_id = str(uuid.uuid4())
    r = await client.post("/api/v1/safety/sos", headers=rider, json={"client_event_id": alert_id, "lat": 31.45,
                                                                      "lng": 74.35})
    alert = r.json()["data"]
    assert r.status_code == 201 and alert["notified"] is True and alert["tracking_url"].endswith(f"/t/{alert_id}")
    # Replay of the same alert queues nothing new.
    assert (await client.post("/api/v1/safety/sos", headers=rider, json={"client_event_id": alert_id})).status_code == 200

    rows = await outbox_for_alert(alert["id"])
    assert sorted((x.channel, x.kind, x.phone) for x in rows) == sorted([
        ("push", "sos_alert", None), ("sms", "sos_sms", mum_phone), ("sms", "sos_sms", friend_phone)])
    sms_row = next(x for x in rows if x.channel == "sms")
    assert f"/t/{alert_id}" in sms_row.body and "Ayesha" in sms_row.body and "15" in sms_row.body
    assert sms_row.expires_at - sms_row.created_at <= timedelta(hours=1, seconds=5)

    friend_id = await me(client, friend)
    push = FakePush()
    async with get_sessionmaker()() as s:  # no SMS provider chosen yet: texts wait, push goes
        out = await relay.relay_once(s, push, datetime.now(UTC), only_users={friend_id},
                                     only_phones={mum_phone, friend_phone})
    assert out["sent"] == 1 and out["sms_waiting"] == 2 and push.sent[0][0] == "friend-tok"
    sms = FakeSms()
    async with get_sessionmaker()() as s:  # once a provider exists, the waiting texts go out
        out = await relay.relay_once(s, FakePush(), datetime.now(UTC) + timedelta(minutes=2),
                                     only_phones={mum_phone, friend_phone}, sms=sms)
    assert out["sent"] == 2 and {p for p, _ in sms.sent} == {mum_phone, friend_phone}


async def test_im_safe_resolves_and_stops_unsent_texts(client, firebase_token):
    rider = await login_with(client, firebase_token, phone(), "Ayesha Khan")
    await client.put("/api/v1/me/emergency-contacts", headers=rider,
                     json={"contacts": [{"name": "Ammi", "phone_e164": phone()}]})
    alert_id = str(uuid.uuid4())
    event = (await client.post("/api/v1/safety/sos", headers=rider, json={"client_event_id": alert_id})).json()["data"]
    r = await client.post(f"/api/v1/safety/sos/{alert_id}/safe", headers=rider)
    assert r.status_code == 200 and r.json()["data"]["status"] == "RESOLVED"
    assert [x.status for x in await outbox_for_alert(event["id"])] == ["expired"]
    assert (await client.get(f"/api/v1/track/{alert_id}")).json()["data"]["safe"] is True
    other = await login_with(client, firebase_token, phone(), "Someone Else")
    assert (await client.post(f"/api/v1/safety/sos/{alert_id}/safe", headers=other)).status_code == 404


async def test_no_im_safe_within_30_seconds_escalates_once(client, firebase_token):
    rider = await login_with(client, firebase_token, phone(), "Ayesha Khan")
    rid = await me(client, rider)
    ids = [str(uuid.uuid4()) for _ in range(2)]
    for a in ids:
        await client.post("/api/v1/safety/sos", headers=rider, json={"client_event_id": a})
    await client.post(f"/api/v1/safety/sos/{ids[1]}/safe", headers=rider)
    now = datetime.now(UTC)
    async with get_sessionmaker()() as s:
        assert await safety.escalate_due(s, now + timedelta(seconds=10), only_reporters=[rid]) == 0  # too early
    async with get_sessionmaker()() as s:
        assert await safety.escalate_due(s, now + timedelta(seconds=31), only_reporters=[rid]) == 1  # not the safe one
    async with get_sessionmaker()() as s:
        assert await safety.escalate_due(s, now + timedelta(seconds=60), only_reporters=[rid]) == 0  # once only
    assert (await client.get(f"/api/v1/track/{ids[0]}")).json()["data"]["escalated"] is True


async def test_public_tracking_shows_the_car_and_expires_after_24_hours(client, firebase_token, at):
    driver, rider, trip = await matched_trip(client, firebase_token, at)
    assert (await client.post(f"/api/v1/trips/{trip['id']}/start", headers=driver)).status_code == 200
    await upload(client, driver, trip["id"], samples(1, [0] * 3, 0))
    alert_id = str(uuid.uuid4())
    await client.post("/api/v1/safety/sos", headers=rider,
                      json={"client_event_id": alert_id, "trip_id": trip["id"], "lat": 31.45, "lng": 74.35})
    at(datetime.now(UTC))  # the SOS is stamped with the real time; the 24 h window counts from it
    data = (await client.get(f"/api/v1/track/{alert_id}")).json()["data"]  # no sign-in needed
    assert data["name"] == "Ayesha" and data["sos_location"] == {"lat": 31.45, "lng": 74.35}
    assert data["vehicle"]["trip_status"] == "in_progress" and data["safe"] is False
    page = await client.get(f"/t/{alert_id}")
    assert page.status_code == 200 and alert_id in page.text and "tel:15" in page.text
    assert (await client.get("/t/<script>alert(1)</script>")).status_code == 404
    assert (await client.get(f"/api/v1/track/{uuid.uuid4()}")).status_code == 404
    at(datetime.now(UTC) + timedelta(hours=25))
    assert (await client.get(f"/api/v1/track/{alert_id}")).status_code == 404


async def test_account_deletion_removes_emergency_contacts(client, firebase_token):
    h = await login_with(client, firebase_token, phone(), "Ayesha Khan")
    uid = await me(client, h)
    await client.put("/api/v1/me/emergency-contacts", headers=h,
                     json={"contacts": [{"name": "Ammi", "phone_e164": phone()}]})
    assert (await client.delete("/api/v1/me", headers=h)).status_code == 200
    async with get_sessionmaker()() as s:
        n = (await s.execute(text("SELECT count(*) FROM emergency_contacts WHERE user_id = :u"), {"u": uid})).scalar()
        await s.execute(text("UPDATE users SET firebase_uid = :f WHERE id = :u"),
                        {"f": f"pytest-deleted-{uid}", "u": uid})  # let the fixture clean it up
        await s.commit()
    assert n == 0
