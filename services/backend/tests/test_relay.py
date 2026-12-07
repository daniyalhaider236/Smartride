"""Outbox and relay (Task-2.7, Task-3.8; ADR-0002 §2.3, FR14-02). Sunday data only; the relay is scoped to the
test's own users and uses a fake push provider, so no real phone is ever contacted."""

from datetime import UTC, date, datetime, timedelta

from sqlalchemy import select, text

from tests.test_anomalies import samples, upload
from tests.test_tracking import matched_trip
from tests.test_matching import (  # noqa: F401 - the autouse guard keeps these tests off real data
    ON_ROUTE, SAT_LOCKED, SAT_MORNING, SUNDAY, make_driver, make_rider, run, sunday_is_free_of_real_data)

from app.adapters.ports import PushFailed, PushTokenInvalid
from app.core.db import get_sessionmaker
from app.db.models import Outbox, PushToken
from app.services import outbox, relay


class FakePush:
    def __init__(self, fail: Exception | None = None):
        self.sent, self.fail = [], fail

    async def send(self, token, title, body, data):
        if self.fail:
            raise self.fail
        self.sent.append((token, title, body, data))


async def me(client, h):
    return (await client.get("/api/v1/me", headers=h)).json()["data"]["id"]


async def rows(user_id):
    async with get_sessionmaker()() as s:
        return (await s.execute(select(Outbox).where(Outbox.user_id == user_id)
                                .order_by(Outbox.created_at))).scalars().all()


async def relay_for(users, provider, now=None):
    async with get_sessionmaker()() as s:
        return await relay.relay_once(s, provider, now or datetime.now(UTC), only_users=set(users))


async def register(client, h, device="phone-1", token="tok-1"):
    r = await client.put("/api/v1/me/push-token", headers=h, json={"device_id": device, "token": token})
    assert r.status_code == 200, r.text


async def test_safety_alert_is_queued_with_the_incident_and_pushed_after_commit(client, firebase_token, at):
    driver, rider, trip = await matched_trip(client, firebase_token, at)
    trip_id, rider_id = trip["id"], await me(client, rider)
    assert (await client.post(f"/api/v1/trips/{trip_id}/start", headers=driver)).status_code == 200
    await upload(client, driver, trip_id, samples(1, [700] * 25, 0))  # 72 s off route
    queued = await rows(rider_id)
    assert [(r.kind, r.status) for r in queued] == [("safety_alert", "pending")]
    assert queued[0].data["type"] == "DEVIATION_ANOMALY" and queued[0].data["trip_id"] == trip_id

    # No device yet: recorded as no_device, not retried forever.
    assert (await relay_for([rider_id], FakePush()))["no_device"] == 1


async def test_relay_sends_high_priority_push_to_every_registered_device(client, firebase_token, at):
    at(SAT_MORNING)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    rid = await me(client, rider)
    await register(client, rider, "phone-1", "tok-1")
    await register(client, rider, "tablet", "tok-2")
    async with get_sessionmaker()() as s:
        await outbox.enqueue(s, rid, "confirm_reminder", "Travelling?", "Skip by 10 PM.", f"t:{rid}")
        await s.commit()
    fake = FakePush()
    assert (await relay_for([rid], fake))["sent"] == 1
    assert sorted(x[0] for x in fake.sent) == ["tok-1", "tok-2"]
    assert fake.sent[0][3]["kind"] == "confirm_reminder" and "outbox_id" in fake.sent[0][3]
    assert (await rows(rid))[0].status == "sent"
    assert (await relay_for([rid], fake))["sent"] == 0  # never twice


async def test_invalid_token_is_deleted_and_failures_back_off_then_die(client, firebase_token, at):
    at(SAT_MORNING)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    rid = await me(client, rider)
    await register(client, rider)
    async with get_sessionmaker()() as s:
        await outbox.enqueue(s, rid, "confirm_reminder", "a", "b", f"x:{rid}")
        await outbox.enqueue(s, rid, "confirm_reminder", "a", "b", f"x:{rid}")  # same key: ignored
        await s.commit()
    assert len(await rows(rid)) == 1

    now = datetime.now(UTC)
    for attempt in range(1, len(relay.BACKOFF) + 2):
        out = await relay_for([rid], FakePush(PushFailed("FCM unavailable")), now)
        row = (await rows(rid))[0]
        if attempt <= len(relay.BACKOFF):
            assert out["retry"] == 1 and row.attempts == attempt
            assert row.next_attempt_at == now + relay.BACKOFF[attempt - 1]
            assert (await relay_for([rid], FakePush(), now))["sent"] == 0  # not due yet
            now = row.next_attempt_at
        else:
            assert out["dead"] == 1 and row.status == "dead" and "unavailable" in row.last_error

    async with get_sessionmaker()() as s:
        await outbox.enqueue(s, rid, "confirm_reminder", "a", "b", f"y:{rid}")
        await s.commit()
    assert (await relay_for([rid], FakePush(PushTokenInvalid("unregistered"))))["no_device"] == 1
    async with get_sessionmaker()() as s:
        assert (await s.execute(select(PushToken).where(PushToken.user_id == rid))).first() is None


async def test_expired_and_rolled_back_notifications_are_never_sent(client, firebase_token, at):
    at(SAT_MORNING)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    rid = await me(client, rider)
    await register(client, rider)
    async with get_sessionmaker()() as s:  # persist-before-fanout: a rolled-back cause leaves nothing to send
        await outbox.enqueue(s, rid, "safety_alert", "a", "b", f"rb:{rid}")
        await s.rollback()
    async with get_sessionmaker()() as s:
        await outbox.enqueue(s, rid, "confirm_reminder", "a", "b", f"old:{rid}",
                             expires_at=datetime.now(UTC) - timedelta(minutes=1))
        await s.commit()
    fake = FakePush()
    assert await relay_for([rid], fake) == {"sent": 0, "no_device": 0, "expired": 1, "retry": 0, "dead": 0}
    assert fake.sent == []


async def test_binding_run_queues_assignment_notices_once_and_advisory_run_none(client, firebase_token, at):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    did, rid = await me(client, driver), await me(client, rider)
    await run(client, driver)  # advisory (before the 22:00 lock): no notices
    assert await rows(rid) == [] and await rows(did) == []
    at(SAT_LOCKED)
    s = await run(client, driver, leg="return")  # binding run after the lock
    assert s["notices_queued"] >= 1
    await run(client, driver, leg="return")  # re-run: nothing new
    r = await rows(rid)
    assert [x.kind for x in r] == ["assignment"] and "Sun 13 Dec" in r[0].title
    outbound = r[0].body
    assert "Bilal" in outbound or "No driver" in outbound


async def test_confirm_reminder_for_tomorrows_open_rides(client, firebase_token, at):
    at(SAT_MORNING)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    rid = await me(client, rider)
    async with get_sessionmaker()() as s:
        n = await outbox.confirm_reminders(s, date.fromisoformat(SUNDAY))
        await outbox.confirm_reminders(s, date.fromisoformat(SUNDAY))
        await s.commit()
    assert n >= 1
    r = await rows(rid)
    assert [x.kind for x in r] == ["confirm_reminder"] and r[0].title == "Travelling Sun 13 Dec?"
    assert r[0].expires_at == datetime(2026, 12, 12, 17, 0, tzinfo=UTC)  # 22:00 PKT lock


async def test_logout_removes_the_device_token(client, firebase_token):
    r = await client.post("/api/v1/auth/exchange-firebase-token",
                          json={"firebase_id_token": firebase_token(), "device_id": "phone-9"})
    data = r.json()["data"]
    h = {"Authorization": f"Bearer {data['access_token']}"}
    await register(client, h, "phone-9", "tok-9")
    uid = await me(client, h)
    assert (await client.post("/api/v1/auth/logout", headers=h,
                              json={"refresh_token": data["refresh_token"]})).status_code == 200
    async with get_sessionmaker()() as s:
        assert (await s.execute(text("SELECT count(*) FROM push_tokens WHERE user_id = :u"), {"u": uid})).scalar() == 0
