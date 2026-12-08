"""Rider no-show prediction and mitigation (Task-5.7; documentation FR07-01..03, UC07, TC-07 steps 1-4)."""

import uuid
from datetime import UTC, date, datetime, time, timedelta

import numpy as np
import pytest
from sqlalchemy import select, update

from tests.test_matching import (  # noqa: F401 - the autouse guard keeps these tests off real data
    COMSATS, DHA, ON_ROUTE, SAT_MORNING, SUNDAY, make_driver, make_rider, run, sunday_is_free_of_real_data)

from app.core.db import get_sessionmaker
from app.db.models import Outbox, RideRisk, Trip
from app.domain.commutes.recurrence import PKT
from app.ml import noshow_model as nm
from app.services import noshow

PICKUP = datetime.combine(date.fromisoformat(SUNDAY), time(7, 45), tzinfo=PKT)  # make_rider's outbound pickup


def test_model_reacts_to_the_documented_signals():
    m = nm.load()
    base = dict(lead_time_hours=10, cancellation_rate=0.05, past_no_shows=0, day_of_week=1, pickup_hour=8.0,
                rain_forecast=False, tenure_weeks=20)
    p0 = m.predict(nm.features(**base))
    assert m.predict(nm.features(**{**base, "past_no_shows": 4})) > p0
    assert m.predict(nm.features(**{**base, "rain_forecast": True})) > p0
    assert m.predict(nm.features(**{**base, "cancellation_rate": 0.6})) > p0
    assert 0 < p0 < 1


def test_fallback_rule_when_the_model_is_missing():
    assert nm.load("does-not-exist.json") is None
    assert nm.rule_risk(0.0, 0) == pytest.approx(0.05) and nm.rule_risk(1.0, 10) == pytest.approx(0.6)


def test_tc07_step1_calibrated_and_better_than_a_constant_guess():
    from app.ml.train_noshow_model import synthetic
    x, y = synthetic(20_000, seed=7)
    m = nm.load()
    p = np.array([m.predict(list(r)) for r in x])
    brier, base = float(np.mean((p - y) ** 2)), float(y.mean() * (1 - y.mean()))
    assert brier < 0.15 and brier < base  # NFR-02, and real skill over always guessing the average rate
    bins = np.quantile(p, np.linspace(0, 1, 11))
    idx = np.clip(np.searchsorted(bins, p, side="right") - 1, 0, 9)
    assert sum(abs(p[idx == b].mean() - y[idx == b].mean()) * (idx == b).mean() for b in range(10)) < 0.03


async def setup(client, firebase_token, at):
    """Sunday trip with Bilal and Imran on the same route: matching seats the rider with one of them, so the other
    one is the standby."""
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    standby = await make_driver(client, firebase_token, "Imran Ali", seats=2, origin=DHA, dest=COMSATS)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    await run(client, driver)
    rid = uuid.UUID((await client.get("/api/v1/me", headers=rider)).json()["data"]["id"])
    ids = {uuid.UUID((await client.get("/api/v1/me", headers=h)).json()["data"]["id"]) for h in (driver, standby)}
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=rider)).json()["data"][0]
    async with get_sessionmaker()() as s:
        assigned = (await s.execute(select(Trip.driver_id).where(Trip.id == uuid.UUID(trip["id"])))).scalar_one()
    standby_id = next(i for i in ids if i != assigned)
    async with get_sessionmaker()() as s:
        out = await noshow.score_rides(s, date.fromisoformat(SUNDAY), SAT_MORNING, only_riders=[rid])
        await s.commit()
        risk = (await s.execute(select(RideRisk))).scalars().all()
    assert out["rides_scored"] == 1 and out["model"] == nm.load().version
    mine = await ride_ids(client, rider)
    ride_id = next(r.ride_id for r in risk if r.ride_id in mine)
    async with get_sessionmaker()() as s:  # TC-07 step 2: inject a rider with P = 0.70
        await s.execute(update(RideRisk).where(RideRisk.ride_id == ride_id).values(p_no_show=0.70))
        await s.commit()
    return rider, rid, ride_id, standby_id


async def ride_ids(client, rider):
    return {uuid.UUID(r["id"]) for r in (await client.get("/api/v1/rides", headers=rider)).json()["data"]}


async def tick(rid, now):
    async with get_sessionmaker()() as s:
        out = await noshow.tick(s, now, only_riders=[rid])
        await s.commit()
    return out


async def kinds(user_id):
    async with get_sessionmaker()() as s:
        return [o.kind for o in (await s.execute(select(Outbox).where(Outbox.user_id == user_id))).scalars()]


async def test_tc07_steps_2_3_reminder_60_minutes_before_then_standby_after_15(client, firebase_token, at):
    rider, rid, ride_id, standby_id = await setup(client, firebase_token, at)
    assert await tick(rid, PICKUP - timedelta(minutes=61)) == {"reminders": 0, "standby_alerts": 0}  # too early
    assert (await tick(rid, PICKUP - timedelta(minutes=60)))["reminders"] == 1
    assert (await tick(rid, PICKUP - timedelta(minutes=59)))["reminders"] == 0  # once only
    assert "noshow_reminder" in await kinds(rid)
    at(PICKUP - timedelta(minutes=58))
    ride = next(r for r in (await client.get("/api/v1/rides", headers=rider)).json()["data"] if r["id"] == str(ride_id))
    assert ride["coming_check"] is True

    assert (await tick(rid, PICKUP - timedelta(minutes=46)))["standby_alerts"] == 0  # only 14 minutes so far
    assert (await tick(rid, PICKUP - timedelta(minutes=45)))["standby_alerts"] == 1
    async with get_sessionmaker()() as s:
        risk = await s.get(RideRisk, ride_id)
    assert risk.standby_driver_id == standby_id  # the other driver: the assigned one is never the standby
    assert "standby_alert" in await kinds(standby_id)


async def test_tc07_step4_im_coming_within_15_minutes_means_no_standby(client, firebase_token, at):
    rider, rid, ride_id, standby_id = await setup(client, firebase_token, at)
    await tick(rid, PICKUP - timedelta(minutes=60))
    at(PICKUP - timedelta(minutes=50))
    r = await client.post(f"/api/v1/rides/{ride_id}/coming", headers=rider)
    assert r.status_code == 200 and r.json()["data"]["coming_check"] is False
    assert await tick(rid, PICKUP - timedelta(minutes=40)) == {"reminders": 0, "standby_alerts": 0}
    assert "standby_alert" not in await kinds(standby_id)


async def test_low_risk_rider_gets_no_reminder(client, firebase_token, at):
    rider, rid, ride_id, _ = await setup(client, firebase_token, at)
    async with get_sessionmaker()() as s:
        await s.execute(update(RideRisk).where(RideRisk.ride_id == ride_id).values(p_no_show=0.30))
        await s.commit()
    assert await tick(rid, PICKUP - timedelta(minutes=30)) == {"reminders": 0, "standby_alerts": 0}
