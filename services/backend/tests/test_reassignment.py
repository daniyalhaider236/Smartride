"""Automated driver reassignment (Task-5.8; documentation FR08-01..03, UC08, TC-08 steps 1-4)."""

import uuid
from datetime import date, datetime, time, timedelta

from sqlalchemy import select

from tests.test_matching import (  # noqa: F401 - the autouse guard keeps these tests off real data
    COMSATS, DHA, ON_ROUTE, SAT_MORNING, SUNDAY, make_driver, make_rider, run, sunday_is_free_of_real_data)

from app.core.db import get_sessionmaker
from app.db.models import DriverScore, Outbox, ReassignmentOffer, Trip, TripReassignment
from app.domain.commutes.recurrence import PKT
from app.services import reassignment

PICKUP = datetime.combine(date.fromisoformat(SUNDAY), time(7, 45), tzinfo=PKT)  # make_rider's outbound pickup
# About 2.8 km north of the DHA -> COMSATS route: outside the 1.5 km backup corridor, inside the 5 km surge radius.
NORTH_DHA = {"point": {"lat": 31.4967, "lng": 74.4083}, "label": "North DHA"}
NORTH_COMSATS = {"point": {"lat": 31.4275, "lng": 74.2101}, "label": "North COMSATS"}


async def me(client, h) -> uuid.UUID:
    return uuid.UUID((await client.get("/api/v1/me", headers=h)).json()["data"]["id"])


async def setup(client, firebase_token, at):
    """Five drivers on the rider's route and one parallel to it. Matching seats the rider with one route driver
    (the primary); the other four are the backup pool, the parallel driver is reachable only by the surge."""
    at(SAT_MORNING)
    names = ["Bilal Ahmed", "Imran Ali", "Hamza Riaz", "Usman Tariq", "Faisal Noor"]
    drivers = {}
    for n in names:
        h = await make_driver(client, firebase_token, n, seats=2)
        drivers[await me(client, h)] = h
    far = await make_driver(client, firebase_token, "Kamran Butt", seats=2, origin=NORTH_DHA, dest=NORTH_COMSATS)
    rider = await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    await run(client, rider)
    trip = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=rider)).json()["data"][0]
    trip_id = uuid.UUID(trip["id"])
    async with get_sessionmaker()() as s:
        primary = (await s.execute(select(Trip.driver_id).where(Trip.id == trip_id))).scalar_one()
    backups = [d for d in drivers if d != primary]
    return {"rider": rider, "rider_id": await me(client, rider), "trip_id": trip_id, "primary": primary,
            "primary_h": drivers[primary], "backups": backups, "h": drivers, "far": await me(client, far),
            "far_h": far}


async def tick(t, now):
    async with get_sessionmaker()() as s:
        out = await reassignment.tick(s, now, only_trips=[t["trip_id"]])
        await s.commit()
    return out


async def outbox_for(user_id, kind):
    async with get_sessionmaker()() as s:
        return list((await s.execute(select(Outbox).where(Outbox.user_id == user_id, Outbox.kind == kind)))
                    .scalars())


async def offers(t):
    async with get_sessionmaker()() as s:
        return list((await s.execute(select(ReassignmentOffer).join(TripReassignment).where(
            TripReassignment.trip_id == t["trip_id"]).order_by(ReassignmentOffer.tier, ReassignmentOffer.rank)))
            .scalars())


async def escalation(t):
    async with get_sessionmaker()() as s:
        return (await s.execute(select(TripReassignment).where(TripReassignment.trip_id == t["trip_id"]))).scalar_one()


async def offer_id_for(client, t, driver_id):
    got = (await client.get("/api/v1/reassignment-offers", headers=t["h"].get(driver_id, t["far_h"]))).json()["data"]
    return next(o["id"] for o in got if o["trip_id"] == str(t["trip_id"]))


async def test_tc08_steps_1_to_3_alert_top3_backups_first_acceptor_wins(client, firebase_token, at):
    t = await setup(client, firebase_token, at)
    weak = t["backups"][0]  # a poor record keeps this driver out of the top 3 of the hybrid score pool
    async with get_sessionmaker()() as s:
        s.add(DriverScore(driver_id=weak, n_trips=40, completion_rate=0.5, punctuality=0.3, rating=2.0,
                          incidents_per_10=2.0, late_cancels_per_10=3.0, ml_p=0.1, alpha=0.2, model_version="test",
                          computed_at=SAT_MORNING))
        await s.commit()

    assert await tick(t, PICKUP - timedelta(minutes=46)) == {"alerted": 0, "backups_offered": 0, "surge_offered": 0,
                                                             "unfilled": 0}
    # Step 1: inactive at T-45 -> primary alerted, and their trip asks "on your way?"
    at(PICKUP - timedelta(minutes=45))
    assert (await tick(t, PICKUP - timedelta(minutes=45)))["alerted"] == 1
    assert len(await outbox_for(t["primary"], "driver_check")) == 1
    mine = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=t["primary_h"])).json()["data"][0]
    assert mine["route_check"] is True
    assert (await tick(t, PICKUP - timedelta(minutes=40)))["backups_offered"] == 0  # nothing before T-30

    # Step 2: still inactive at T-30 -> the top 3 of the scoring pool are asked; the weak driver is not
    at(PICKUP - timedelta(minutes=30))
    assert (await tick(t, PICKUP - timedelta(minutes=30)))["backups_offered"] == 3
    offered = await offers(t)
    assert [o.rank for o in offered] == [1, 2, 3] and {o.tier for o in offered} == {"backup"}
    assert weak not in {o.driver_id for o in offered} and t["primary"] not in {o.driver_id for o in offered}
    assert offered[0].score >= offered[1].score >= offered[2].score
    for o in offered:
        assert len(await outbox_for(o.driver_id, "backup_offer")) == 1

    # Step 3: backup B accepts -> trip transferred, rider told the new captain and ETA; a later acceptor loses
    b, c = offered[1].driver_id, offered[0].driver_id
    at(PICKUP - timedelta(minutes=28))
    r = await client.post(f"/api/v1/reassignment-offers/{await offer_id_for(client, t, b)}/accept", headers=t["h"][b])
    assert r.status_code == 200, r.text
    assert datetime.fromisoformat(r.json()["data"]["eta"]) >= PICKUP
    late = await client.post(f"/api/v1/reassignment-offers/{offered[0].id}/accept", headers=t["h"][c])
    assert late.status_code == 409
    async with get_sessionmaker()() as s:
        trip = await s.get(Trip, t["trip_id"])
        assert trip.driver_id == b and trip.active_seats <= trip.capacity and trip.route_confirmed_at is not None
    seen = (await client.get(f"/api/v1/trips/{t['trip_id']}", headers=t["rider"])).json()["data"]
    assert seen["driver"]["first_name"] in {"Bilal", "Imran", "Hamza", "Usman", "Faisal"}
    told = await outbox_for(t["rider_id"], "driver_changed")
    assert len(told) == 1 and "eta" in told[0].data and told[0].title.startswith("New driver: ")
    assert len(await outbox_for(t["primary"], "driver_changed")) == 1
    assert len(await outbox_for(c, "offer_closed")) == 1
    gone = (await client.get(f"/api/v1/trips?date={SUNDAY}", headers=t["primary_h"])).json()["data"]
    assert gone == []  # the trip left the primary's list
    ra = await escalation(t)
    assert ra.state == "reassigned" and ra.new_driver_id == b
    assert [e["event"] for e in ra.log] == ["primary_alerted", "backups_queried", "reassigned"]  # escalation log
    assert (await tick(t, PICKUP - timedelta(minutes=20)))["surge_offered"] == 0  # closed: no surge


async def test_tc08_step4_surge_broadcast_then_unfilled(client, firebase_token, at):
    t = await setup(client, firebase_token, at)
    await tick(t, PICKUP - timedelta(minutes=45))
    await tick(t, PICKUP - timedelta(minutes=30))
    backups = {o.driver_id for o in await offers(t)}
    at(PICKUP - timedelta(minutes=25))
    for d in backups:  # every backup declines
        r = await client.post(f"/api/v1/reassignment-offers/{await offer_id_for(client, t, d)}/decline",
                              headers=t["h"][d])
        assert r.status_code == 200 and r.json()["data"]["status"] == "declined"

    # No acceptance by T-20 -> surge single broadcast, wider radius (reaches the parallel driver); rider informed
    assert (await tick(t, PICKUP - timedelta(minutes=20)))["surge_offered"] == 2
    surge = [o for o in await offers(t) if o.tier == "surge"]
    assert {o.driver_id for o in surge} == {t["far"], *(set(t["backups"]) - backups)}
    assert surge[0].driver_id != t["far"]  # nearest first
    assert [o.title for o in await outbox_for(t["rider_id"], "driver_changed")] == ["Finding you another driver"]

    # Nobody takes it by pickup time -> unfilled: offers withdrawn, rider told, primary still holds the trip
    assert (await tick(t, PICKUP))["unfilled"] == 1
    ra = await escalation(t)
    assert ra.state == "unfilled"
    assert [e["event"] for e in ra.log] == ["primary_alerted", "backups_queried", "declined", "declined",
                                            "declined", "surge_broadcast", "unfilled"]
    assert all(o.response in ("declined", "withdrawn") for o in await offers(t))
    assert len(await outbox_for(t["rider_id"], "driver_changed")) == 2
    async with get_sessionmaker()() as s:
        assert (await s.get(Trip, t["trip_id"])).driver_id == t["primary"]


async def test_surge_driver_can_take_the_trip(client, firebase_token, at):
    t = await setup(client, firebase_token, at)
    for minutes in (45, 30, 20):
        await tick(t, PICKUP - timedelta(minutes=minutes))
    at(PICKUP - timedelta(minutes=15))
    r = await client.post(f"/api/v1/reassignment-offers/{await offer_id_for(client, t, t['far'])}/accept",
                          headers=t["far_h"])
    assert r.status_code == 200, r.text
    async with get_sessionmaker()() as s:
        trip = await s.get(Trip, t["trip_id"])
        assert trip.driver_id == t["far"]
    assert (await escalation(t)).log[-1]["tier"] == "surge"


async def test_primary_resumes_before_escalation_ends(client, firebase_token, at):
    """UC08 alternative: the primary confirms after the backups were asked -> assignment retained."""
    t = await setup(client, firebase_token, at)
    await tick(t, PICKUP - timedelta(minutes=45))
    await tick(t, PICKUP - timedelta(minutes=30))
    first = (await offers(t))[0]
    at(PICKUP - timedelta(minutes=27))
    r = await client.post(f"/api/v1/trips/{t['trip_id']}/on-my-way", headers=t["primary_h"])
    assert r.status_code == 200 and r.json()["data"]["route_check"] is False
    assert (await escalation(t)).state == "primary_resumed"
    assert len(await outbox_for(first.driver_id, "offer_closed")) == 1
    r = await client.post(f"/api/v1/reassignment-offers/{first.id}/accept", headers=t["h"][first.driver_id])
    assert r.status_code == 409
    assert (await tick(t, PICKUP - timedelta(minutes=20)))["surge_offered"] == 0


async def test_confirmed_primary_is_never_alerted(client, firebase_token, at):
    t = await setup(client, firebase_token, at)
    at(PICKUP - timedelta(minutes=50))
    assert (await client.post(f"/api/v1/trips/{t['trip_id']}/on-my-way", headers=t["primary_h"])).status_code == 200
    assert (await tick(t, PICKUP - timedelta(minutes=45)))["alerted"] == 0
    assert await outbox_for(t["primary"], "driver_check") == []
    other = t["h"][t["backups"][0]]
    assert (await client.post(f"/api/v1/trips/{t['trip_id']}/on-my-way", headers=other)).status_code == 404


async def test_two_simultaneous_acceptors_exactly_one_wins(client, firebase_token, at):
    import asyncio

    from app.core.envelope import AppError
    from app.db.models import User
    t = await setup(client, firebase_token, at)
    await tick(t, PICKUP - timedelta(minutes=45))
    await tick(t, PICKUP - timedelta(minutes=30))
    a, b = (await offers(t))[:2]
    now = PICKUP - timedelta(minutes=29)

    async def take(o):
        async with get_sessionmaker()() as s:
            try:
                await reassignment.accept(s, await s.get(User, o.driver_id), o.id, now)
                await s.commit()
                return o.driver_id
            except AppError:
                await s.rollback()
                return None
    won = [w for w in await asyncio.gather(take(a), take(b)) if w]
    assert len(won) == 1
    async with get_sessionmaker()() as s:
        assert (await s.get(Trip, t["trip_id"])).driver_id == won[0]
