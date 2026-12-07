"""Anomalies raised from real GPS uploads and persisted (Task-5.4; FR11-02/03, TC-11). Sunday data only."""

from datetime import timedelta

from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

from tests.test_corridor import at_offset
from tests.test_matching import SAT_MORNING  # noqa: F401
from tests.test_tracking import matched_trip
from tests.test_matching import sunday_is_free_of_real_data  # noqa: F401 - keeps these tests off real data

from app.core.config import get_settings

BASE = SAT_MORNING - timedelta(minutes=30)


def samples(start_seq, offsets, start_s, every_s=3.0, speed=10.0, along0=1000.0):
    return [{"seq": start_seq + i, "lat": at_offset(along0 + 30 * i, off)[0], "lng": at_offset(along0 + 30 * i, off)[1],
             "event_time": (BASE + timedelta(seconds=start_s + every_s * i)).isoformat(), "speed_mps": speed}
            for i, off in enumerate(offsets)]


async def events(trip_id):
    engine = create_async_engine(get_settings().database_url.get_secret_value())
    async with engine.connect() as conn:
        rows = (await conn.execute(text(
            "SELECT type, status, reporter_id, evidence FROM safety_events WHERE trip_id = :t ORDER BY created_at"),
            {"t": trip_id})).mappings().all()
    await engine.dispose()
    return rows


async def start(client, firebase_token, at):
    driver, rider, trip = await matched_trip(client, firebase_token, at)
    assert (await client.post(f"/api/v1/trips/{trip['id']}/start", headers=driver)).status_code == 200
    return driver, trip["id"]


async def upload(client, driver, trip_id, batch):
    r = await client.post(f"/api/v1/trips/{trip_id}/locations", headers=driver, json={"device_id": "d1", "samples": batch})
    assert r.status_code == 200, r.text


async def test_deviation_is_persisted_once_across_uploads(client, firebase_token, at):
    driver, trip_id = await start(client, firebase_token, at)
    await upload(client, driver, trip_id, samples(1, [0] * 10, 0))
    assert await events(trip_id) == []
    await upload(client, driver, trip_id, samples(11, [700] * 15, 30))  # 42 s outside: not yet
    assert await events(trip_id) == []
    await upload(client, driver, trip_id, samples(26, [700] * 15, 75))  # now past 60 s
    await upload(client, driver, trip_id, samples(41, [700] * 15, 120))  # same episode continues
    rows = await events(trip_id)
    assert [(r["type"], r["status"], r["reporter_id"]) for r in rows] == [("DEVIATION_ANOMALY", "NEW", None)]
    assert rows[0]["evidence"]["engine"] == "corridor_v1"


async def test_an_episode_longer_than_the_look_back_window_is_still_one_incident(client, firebase_token, at):
    driver, trip_id = await start(client, firebase_token, at)
    for k in range(6):  # 6 x 50 fixes x 3 s = 15 minutes outside, uploaded in batches
        await upload(client, driver, trip_id, samples(1 + 50 * k, [900] * 50, 150 * k))
    assert [r["type"] for r in await events(trip_id)] == ["DEVIATION_ANOMALY"]


async def test_returning_and_leaving_again_is_a_new_incident(client, firebase_token, at):
    driver, trip_id = await start(client, firebase_token, at)
    await upload(client, driver, trip_id, samples(1, [700] * 25 + [0] * 10 + [700] * 25, 0))
    assert [r["type"] for r in await events(trip_id)] == ["DEVIATION_ANOMALY", "DEVIATION_ANOMALY"]


async def test_unscheduled_stop_is_persisted(client, firebase_token, at):
    driver, trip_id = await start(client, firebase_token, at)
    stopped = [{**s, "lat": at_offset(5000, 20)[0], "lng": at_offset(5000, 20)[1], "speed_mps": 0.1}
               for s in samples(1, [0] * 110, 0)]
    await upload(client, driver, trip_id, stopped)
    assert [r["type"] for r in await events(trip_id)] == ["UNSCHEDULED_STOP"]
