"""Fare negotiation and wallet settlement (Task-2.6; documentation FR09-01..03, UC09, TC-09 steps 1-4)."""

import uuid
from datetime import UTC, datetime

import pytest
from sqlalchemy import select, text
from sqlalchemy.exc import DBAPIError

from tests.test_admin import console
from tests.test_matching import (  # noqa: F401 - the autouse guard keeps these tests off real data
    ON_ROUTE, SAT_MORNING, SUNDAY, make_driver, make_rider, run, sunday_is_free_of_real_data)

from app.core.db import get_sessionmaker
from app.db.models import DailyRideInstance, Outbox, Trip
from app.domain.billing import fare as fx

SUNDAY_0700 = datetime(2026, 12, 13, 2, 0, tzinfo=UTC)


async def setup(client, firebase_token, at):
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    await run(client, rider)
    rides = (await client.get(f"/api/v1/rides?from={SUNDAY}&to={SUNDAY}", headers=rider)).json()["data"]
    ride = next(r for r in rides if r["leg"] == "outbound" and r["status"] == "assigned")
    return driver, rider, ride["id"]


async def act(client, h, fare_id, action, amount=None):
    return await client.post(f"/api/v1/fares/{fare_id}/{action}", headers=h, json={"amount_pkr": amount})


def test_baseline_formula_matches_the_genesis_example_ratios():
    b = fx.baseline(14_000, 1000, 270)  # 14 km in a 1000 cc car at 270 PKR/L
    assert b.fuel_cost == 250  # 14 * 6.5 / 100 * 270 = 245.7 -> 250
    assert (b.fair_low, b.fair_high, b.market_fair) == (290, 370, 330)
    assert fx.litres_per_100km(1300) == 7.5 and fx.litres_per_100km(None) == 6.5
    assert fx.flagged(430, 330) and not fx.flagged(420, 330)  # +30.3 % flagged, +27.3 % not
    assert fx.week_start(datetime(2026, 12, 13).date()).isoformat() == "2026-12-07"


async def test_tc09_baseline_flagged_offer_counter_accept_ledger(client, firebase_token, at):
    driver, rider, ride_id = await setup(client, firebase_token, at)

    # Step 1: baseline and fair range shown before any bid
    f = (await client.get(f"/api/v1/rides/{ride_id}/fare", headers=rider)).json()["data"]
    assert f["bids"] == [] and f["turn"] == "rider" and f["status"] == "open"
    assert f["fair_low_pkr"] < f["market_fair_pkr"] < f["fair_high_pkr"] and f["fuel_cost_pkr"] < f["fair_low_pkr"]
    expected = fx.baseline(f["distance_km"] * 1000, None, f["fuel_price"])
    assert abs(expected.market_fair - f["market_fair_pkr"]) <= 10
    assert 10 < f["distance_km"] < 20  # Walton to COMSATS along the route
    again = (await client.get(f"/api/v1/rides/{ride_id}/fare", headers=rider)).json()["data"]
    assert again["id"] == f["id"]  # one session per ride
    fid, fair = f["id"], f["market_fair_pkr"]

    # Turn order: the driver cannot counter before an offer
    assert (await act(client, driver, fid, "counter", fair)).status_code == 409

    # Step 2: an offer 40 % above the baseline is flagged
    r = await act(client, rider, fid, "offer", round(fair * 1.4))
    assert r.status_code == 200, r.text
    bid = r.json()["data"]["bids"][-1]
    assert bid["flagged"] is True and bid["deviation_pct"] == pytest.approx(40, abs=2)
    assert r.json()["data"]["turn"] == "driver"
    assert (await act(client, rider, fid, "offer", fair)).status_code == 409  # wait for the driver

    # Step 3: driver counters, rider accepts -> fare_agreed on the ride
    r = await act(client, driver, fid, "counter", fair + 20)
    assert r.status_code == 200 and r.json()["data"]["bids"][-1]["flagged"] is False
    r = await act(client, rider, fid, "accept")
    assert r.status_code == 200 and r.json()["data"]["status"] == "agreed"
    assert r.json()["data"]["agreed_pkr"] == fair + 20
    rides = (await client.get(f"/api/v1/rides?from={SUNDAY}&to={SUNDAY}", headers=rider)).json()["data"]
    assert next(x for x in rides if x["id"] == ride_id)["fare_agreed_pkr"] == fair + 20
    assert (await act(client, driver, fid, "counter", 999)).status_code == 409  # closed

    # Step 4: escrow entries and the weekly settlement row
    w = (await client.get("/api/v1/me/wallet", headers=rider)).json()["data"]
    assert [e["entry"] for e in w["entries"]] == ["escrow_hold"] and w["escrow_balance_pkr"] == -(fair + 20)
    assert w["settlements"][0]["week_start"] == "2026-12-07" and w["settlements"][0]["amount_pkr"] == fair + 20
    dw = (await client.get("/api/v1/me/wallet", headers=driver)).json()["data"]
    assert dw["escrow_balance_pkr"] == fair + 20 and dw["settlements"][0]["status"] == "open"

    # Agreed fare immutable; ledger rows cannot be edited
    async with get_sessionmaker()() as s:
        with pytest.raises(DBAPIError):
            await s.execute(text("UPDATE daily_ride_instances SET fare_agreed_pkr = 1 WHERE id = :i"), {"i": ride_id})
    async with get_sessionmaker()() as s:
        with pytest.raises(DBAPIError):
            await s.execute(text("UPDATE wallet_entries SET amount_pkr = 0 WHERE ride_id = :i"), {"i": ride_id})

    # The driver confirms the week's cash: both balances go to zero, the rider is told
    at(SUNDAY_0700)
    sid = dw["settlements"][0]["id"]
    r = await client.post(f"/api/v1/me/wallet/settlements/{sid}/settle", headers=driver)
    assert r.status_code == 200 and r.json()["data"]["escrow_balance_pkr"] == 0
    assert (await client.post(f"/api/v1/me/wallet/settlements/{sid}/settle", headers=driver)).status_code == 409
    assert (await client.get("/api/v1/me/wallet", headers=rider)).json()["data"]["escrow_balance_pkr"] == 0
    assert (await client.post(f"/api/v1/me/wallet/settlements/{sid}/settle", headers=rider)).status_code == 404

    # Flagged session visible in the dispatcher audit view (Q1.11)
    await console(client, "dispatcher")
    audit = (await client.get("/api/v1/admin/fares")).json()["data"]
    mine = next(a for a in audit if a["id"] == fid)
    assert mine["flagged"] is True and [b["action"] for b in mine["bids"]] == ["offer", "counter", "accept"]


async def test_either_side_may_let_the_baseline_stand(client, firebase_token, at):
    driver, rider, ride_id = await setup(client, firebase_token, at)
    f = (await client.get(f"/api/v1/rides/{ride_id}/fare", headers=rider)).json()["data"]
    r = await act(client, driver, f["id"], "baseline")
    assert r.status_code == 200 and r.json()["data"]["agreed_pkr"] == f["market_fair_pkr"]
    async with get_sessionmaker()() as s:
        told = (await s.execute(select(Outbox).where(Outbox.kind == "fare", Outbox.dedup_key.like(f"fare:{f['id']}:%"))
                                )).scalars().all()
    assert len(told) == 2  # both sides hear the agreed fare


async def test_driver_reject_returns_the_ride_to_the_pool(client, firebase_token, at):
    driver, rider, ride_id = await setup(client, firebase_token, at)
    f = (await client.get(f"/api/v1/rides/{ride_id}/fare", headers=rider)).json()["data"]
    await act(client, rider, f["id"], "offer", 60)  # far below the baseline
    r = await act(client, driver, f["id"], "reject")
    assert r.status_code == 200 and r.json()["data"]["status"] == "rejected"
    async with get_sessionmaker()() as s:
        ride = await s.get(DailyRideInstance, uuid.UUID(ride_id))
        trip = await s.get(Trip, uuid.UUID(f["trip_id"]))
    assert ride.status == "confirmed" and ride.trip_id is None and trip.active_seats == 0
    assert (await act(client, rider, f["id"], "offer", 300)).status_code == 409


async def test_bidding_closes_when_the_trip_starts(client, firebase_token, at):
    driver, rider, ride_id = await setup(client, firebase_token, at)
    f = (await client.get(f"/api/v1/rides/{ride_id}/fare", headers=rider)).json()["data"]
    at(SUNDAY_0700)
    assert (await client.post(f"/api/v1/trips/{f['trip_id']}/start", headers=driver)).status_code == 200
    r = await act(client, rider, f["id"], "offer", f["market_fair_pkr"])
    assert r.status_code == 409


async def test_only_the_two_parties_see_a_fare_and_amounts_are_checked(client, firebase_token, at):
    driver, rider, ride_id = await setup(client, firebase_token, at)
    stranger = await make_rider(client, firebase_token, "Sara Ali", ON_ROUTE)
    f = (await client.get(f"/api/v1/rides/{ride_id}/fare", headers=rider)).json()["data"]
    assert (await client.get(f"/api/v1/fares/{f['id']}", headers=stranger)).status_code == 404
    assert (await client.get(f"/api/v1/rides/{ride_id}/fare", headers=stranger)).status_code == 404
    assert (await act(client, rider, f["id"], "offer", 10)).status_code == 422
    assert (await act(client, rider, f["id"], "counter", 300)).status_code == 422  # riders offer, drivers counter
    listed = (await client.get("/api/v1/fares?status=open", headers=driver)).json()["data"]
    assert [x["id"] for x in listed] == [f["id"]] and listed[0]["role"] == "driver" and listed[0]["with"] == "Ayesha"
