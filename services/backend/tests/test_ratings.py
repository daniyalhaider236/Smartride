"""Two-way ratings, punctuality and matching priority (Task-5.9; documentation FR14-01, UC14, TC-14 steps 1-4)."""

import uuid
from datetime import timedelta

import pytest
from sqlalchemy import select, text
from sqlalchemy.exc import DBAPIError

from tests.test_matching import make_rider  # noqa: F401 - guard below keeps these tests off real data
from tests.test_matching import ON_ROUTE, SAT_MORNING, sunday_is_free_of_real_data  # noqa: F401
from tests.test_tracking import matched_trip

from app.core.db import get_sessionmaker
from app.db.models import DriverScore, Rating, User
from app.domain.matching import ga
from app.domain.scoring import driver_score as ds
from app.domain.scoring import ratings as rr
from app.services import driver_scores


async def completed_trip(client, firebase_token, at, drop=True):
    driver, rider, trip = await matched_trip(client, firebase_token, at)
    base, member = f"/api/v1/trips/{trip['id']}", trip["members"][0]["id"]
    await client.post(f"{base}/start", headers=driver)
    if drop:
        for step in ("arrived", "onboard", "dropped_off"):
            await client.post(f"{base}/members/{member}/{step}", headers=driver)
    assert (await client.post(f"{base}/complete", headers=driver)).json()["data"]["status"] == "completed"
    ride = next(r for r in (await client.get("/api/v1/rides", headers=rider)).json()["data"]
                if r["trip_id"] == trip["id"])
    return driver, rider, trip, ride["id"]


async def me(client, h) -> uuid.UUID:
    return uuid.UUID((await client.get("/api/v1/me", headers=h)).json()["data"]["id"])


def rate(client, h, ride_id, stars, tags=()):
    return client.post("/api/v1/ratings", headers=h, json={"ride_id": ride_id, "stars": stars, "tags": list(tags)})


def test_smoothed_scores_and_priority():
    assert rr.driver_rating(0, 0) == ds.DEFAULT_RATING and rr.driver_punctuality(0, 0) == ds.DEFAULT_PUNCTUALITY
    assert rr.driver_rating(5, 1) == pytest.approx(27.5 / 6)  # one 5-star rating moves 4.5 only to 4.58
    assert rr.rider_punctuality(0, 0, 0) == pytest.approx(0.9) and rr.priority(0.9) == 1.0
    assert rr.rider_punctuality(1, 1, 0) == pytest.approx(2.7 / 4)  # one late tag
    assert rr.priority(rr.rider_punctuality(0, 0, 6)) == rr.PRIORITY_FLOOR  # many no-shows hit the floor
    # TC-14 step 4: alpha 1.0 at 0 trips, 0.2 at 30 (AIDR-0002).
    assert ds.alpha(0) == 1.0 and ds.alpha(30) == 0.2


def test_a_habitually_late_rider_loses_a_contested_seat():
    x, punctual, late = uuid.uuid4(), uuid.uuid4(), uuid.uuid4()
    pairs = [ga.Pair(late, x, 8_000, 300, priority=0.6), ga.Pair(punctual, x, 8_000, 300)]
    assert ga.greedy(pairs, {x: 1}) == {punctual: x}
    assert ga.optimise(pairs, {x: 1}, seed=1, population=20, generations=10).plan == {punctual: x}
    # Equal priorities: unchanged behaviour (both ways round, order falls back to the index).
    same = [ga.Pair(late, x, 8_000, 300), ga.Pair(punctual, x, 8_000, 300)]
    assert len(ga.greedy(same, {x: 1})) == 1


async def test_tc14_two_way_ratings_feed_scores_and_punctuality(client, firebase_token, at):
    driver, rider, trip, ride_id = await completed_trip(client, firebase_token, at)
    driver_id, rider_id = await me(client, driver), await me(client, rider)

    # Both sides see the ride as waiting for a rating, with their own tag lists.
    rp = (await client.get("/api/v1/ratings/pending", headers=rider)).json()["data"]
    assert [(p["ride_id"], p["with"], p["rater_role"]) for p in rp] == [(ride_id, "Bilal", "rider")]
    assert "clean_vehicle" in [t["key"] for t in rp[0]["tags"]]
    dp = (await client.get("/api/v1/ratings/pending", headers=driver)).json()["data"]
    assert [(p["ride_id"], p["with"]) for p in dp] == [(ride_id, "Ayesha")]
    assert "clean_vehicle" not in [t["key"] for t in dp[0]["tags"]]

    # Step 1: both ratings stored against the ride instance.
    r = await rate(client, rider, ride_id, 5, ["always_on_time", "clean_vehicle"])
    assert r.status_code == 201, r.text
    assert r.json()["data"]["rater_role"] == "rider" and r.json()["data"]["tags"] == ["always_on_time", "clean_vehicle"]
    assert (await rate(client, driver, ride_id, 3, ["late_to_pickup"])).status_code == 201
    async with get_sessionmaker()() as s:
        rows = (await s.execute(select(Rating).where(Rating.ride_id == uuid.UUID(ride_id)))).scalars().all()
    assert {(x.rater_id, x.ratee_id, x.stars) for x in rows} == {(rider_id, driver_id, 5), (driver_id, rider_id, 3)}
    assert (await client.get("/api/v1/ratings/pending", headers=rider)).json()["data"] == []

    # Step 2: a duplicate is rejected by the unique ride-rater constraint; rows cannot be edited.
    assert (await rate(client, rider, ride_id, 1)).status_code == 409
    async with get_sessionmaker()() as s:
        with pytest.raises(DBAPIError):
            await s.execute(text("UPDATE ratings SET stars = 1 WHERE ride_id = :r"), {"r": ride_id})

    # Step 3: nightly scoring refreshes the rule-score inputs and the rider's punctuality.
    async with get_sessionmaker()() as s:
        await driver_scores.refresh_all(s, SAT_MORNING + timedelta(days=1), only=[driver_id])
        out = await driver_scores.refresh_riders(s, SAT_MORNING + timedelta(days=1))
        row = await s.get(DriverScore, driver_id)
        score = type("Score", (), {k: getattr(row, k) for k in ("rating", "punctuality", "n_trips", "alpha")})
        punctuality = (await s.execute(select(User.punctuality_score).where(User.id == rider_id))).scalar_one()
        await s.rollback()  # leave real users' punctuality to the nightly job
    assert score.rating == pytest.approx(rr.driver_rating(5, 1)) and score.rating != ds.DEFAULT_RATING
    assert score.punctuality == pytest.approx(rr.driver_punctuality(1, 0))
    # Step 4: one completed trip, so alpha is just below 1.0 (1.0 at 0 trips, 0.2 at 30).
    assert score.n_trips == 1 and score.alpha == pytest.approx(ds.alpha(1))
    assert punctuality == pytest.approx(rr.rider_punctuality(1, 1, 0)) and out["riders"] >= 1
    assert rr.priority(punctuality) < 1.0  # this rider now loses contested seats


async def test_who_and_when_may_rate(client, firebase_token, at):
    driver, rider, trip, ride_id = await completed_trip(client, firebase_token, at)
    stranger = await make_rider(client, firebase_token, "Sara Ali", ON_ROUTE)
    assert (await rate(client, stranger, ride_id, 4)).status_code == 404
    assert (await rate(client, rider, str(uuid.uuid4()), 4)).status_code == 404
    assert (await rate(client, rider, ride_id, 4, ["late_to_pickup", "polite"])).status_code == 422  # driver-only tag
    assert (await rate(client, rider, ride_id, 6)).status_code == 422
    at(SAT_MORNING + timedelta(days=rr.RATE_WITHIN_DAYS + 2))  # past the rating window
    assert (await client.get("/api/v1/ratings/pending", headers=rider)).json()["data"] == []
    assert (await rate(client, rider, ride_id, 4)).status_code == 409


async def test_unfinished_or_no_show_rides_cannot_be_rated(client, firebase_token, at):
    driver, rider, trip, ride_id = await completed_trip(client, firebase_token, at, drop=False)  # rider no-show
    assert (await rate(client, driver, ride_id, 1)).status_code == 409
    assert (await client.get("/api/v1/ratings/pending", headers=driver)).json()["data"] == []
    # The no-show still counts against the rider's punctuality.
    async with get_sessionmaker()() as s:
        await driver_scores.refresh_riders(s, SAT_MORNING + timedelta(days=1))
        p = (await s.execute(select(User.punctuality_score).where(User.id == await me(client, rider)))).scalar_one()
        await s.rollback()
    assert p == pytest.approx(rr.rider_punctuality(0, 0, 1))
