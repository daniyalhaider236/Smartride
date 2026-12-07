"""SOS save (Phase F3): persisted first, idempotent per client_event_id, trip access checked. Sunday data only."""

import uuid

from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

from app.core.config import get_settings
from tests.test_matching import login
from tests.test_tracking import matched_trip, sunday_is_free_of_real_data  # noqa: F401


async def _stored(event_id):
    e = create_async_engine(get_settings().database_url.get_secret_value())
    async with e.connect() as c:
        row = (await c.execute(text("SELECT type, status, ST_Y(location), ST_X(location), trip_id FROM safety_events "
                                    "WHERE id = :i"), {"i": event_id})).first()
    await e.dispose()
    return row


async def test_rider_sos_is_saved_once(client, firebase_token, at):
    _, rider, trip = await matched_trip(client, firebase_token, at)
    body = {"client_event_id": f"sos-{uuid.uuid4().hex}", "trip_id": trip["id"], "lat": 31.45, "lng": 74.35,
            "event_time": "2026-12-12T05:00:00Z"}
    r = await client.post("/api/v1/safety/sos", json=body, headers=rider)
    assert r.status_code == 201, r.text
    alert = r.json()["data"]
    assert alert["status"] == "NEW" and alert["notified"] is False and alert["location"] == {"lat": 31.45, "lng": 74.35}
    row = await _stored(alert["id"])
    assert row[0] == "SOS" and row[1] == "NEW" and (row[2], row[3]) == (31.45, 74.35) and str(row[4]) == trip["id"]

    again = await client.post("/api/v1/safety/sos", json=body, headers=rider)
    assert again.status_code == 200 and again.json()["data"]["id"] == alert["id"]  # retry does not duplicate


async def test_sos_without_location_or_trip_is_still_saved(client, firebase_token, at):
    h = await login(client, firebase_token, "Omar")
    r = await client.post("/api/v1/safety/sos", json={"client_event_id": f"sos-{uuid.uuid4().hex}"}, headers=h)
    assert r.status_code == 201 and r.json()["data"]["location"] is None


async def test_sos_cannot_attach_someone_elses_trip(client, firebase_token, at):
    _, _, trip = await matched_trip(client, firebase_token, at)
    stranger = await login(client, firebase_token, "Omar")
    r = await client.post("/api/v1/safety/sos", headers=stranger,
                          json={"client_event_id": f"sos-{uuid.uuid4().hex}", "trip_id": trip["id"]})
    assert r.status_code == 403
