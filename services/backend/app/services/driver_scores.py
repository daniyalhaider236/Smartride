"""Nightly driver scoring in shadow mode, and fast candidate ranking (Task-5.3; FR04, AIDR-0002 §2.3, NFR-01).

`refresh_all` (worker, 22:40 PKT after the binding run) recomputes every driver's inputs from real trips and safety
events and stores them with the calibrated model probability. Rating and pickup punctuality come from riders' FR14
ratings over 90 days, smoothed toward the old defaults (4.5 stars, 0.9; Task-5.9). `refresh_riders` updates each
rider's punctuality from drivers' ratings and no-shows. `rank_candidates` only reads the stored rows: no model runs
on the request path.
"""

import uuid
from datetime import datetime, timedelta

from sqlalchemy import func, select, text, update
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.models import DriverProfile, DriverScore, User
from app.domain.scoring import driver_score as ds
from app.domain.scoring import ratings as rr
from app.ml import driver_model

INCIDENT_WINDOW = timedelta(days=90)
RATING_WINDOW = timedelta(days=rr.RATING_WINDOW_DAYS)
_DRIVER_RATINGS = text("""
SELECT ratee_id, count(*) AS n, sum(stars) AS star_sum, count(*) FILTER (WHERE :late = ANY(tags)) AS late
FROM ratings WHERE rater_role = 'rider' AND ratee_id = ANY(:ids) AND created_at >= :since GROUP BY ratee_id
""")
_RIDER_EVENTS = text("""
SELECT u, sum(rated) AS rated, sum(late) AS late, sum(no_show) AS no_shows FROM (
  SELECT ratee_id AS u, 1 AS rated, CASE WHEN :late = ANY(tags) THEN 1 ELSE 0 END AS late, 0 AS no_show
  FROM ratings WHERE rater_role = 'driver' AND created_at >= :since
  UNION ALL
  SELECT m.rider_id, 0, 0, 1 FROM trip_members m JOIN trips t ON t.id = m.trip_id
  WHERE m.status = 'no_show' AND t.service_date >= CAST(:since AS date)
) e GROUP BY u
""")
_TRIPS = text("""
SELECT driver_id,
       count(*) FILTER (WHERE status = 'completed') AS completed,
       count(*) FILTER (WHERE status = 'cancelled') AS cancelled
FROM trips WHERE driver_id = ANY(:ids) GROUP BY driver_id
""")
_INCIDENTS = text("""
SELECT t.driver_id, count(*) FROM safety_events e JOIN trips t ON t.id = e.trip_id
WHERE t.driver_id = ANY(:ids) AND e.created_at >= :since GROUP BY t.driver_id
""")


def stats_from(completed: int, cancelled: int, incidents: int, model,
               ratings: tuple[int, float, int] = (0, 0.0, 0)) -> ds.DriverStats:
    """ratings: (count, star sum, count tagged late) from riders in the last 90 days."""
    n = completed
    completion = completed / (completed + cancelled) if completed + cancelled else 1.0
    per10 = incidents / max(n, 1) * 10
    rated, star_sum, late = ratings
    rating, punctual = rr.driver_rating(star_sum, rated), rr.driver_punctuality(rated, late)
    x = driver_model.features(n, completion, punctual, rating, per10, 0.0)
    return ds.DriverStats(n, completion, punctual, rating, per10, 0.0, model.predict(x))


async def refresh_all(session: AsyncSession, now: datetime, only: list[uuid.UUID] | None = None) -> dict:
    """`only` limits the refresh to some drivers (tests)."""
    model = driver_model.load()
    q = select(DriverProfile.user_id)
    ids = list((await session.execute(q.where(DriverProfile.user_id.in_(only)) if only is not None else q)).scalars())
    if not ids:
        return {"drivers": 0}
    trips = {r.driver_id: (r.completed, r.cancelled) for r in (await session.execute(_TRIPS, {"ids": ids})).all()}
    incidents = dict((await session.execute(_INCIDENTS, {"ids": ids, "since": now - INCIDENT_WINDOW})).all())
    rated = {r.ratee_id: (r.n, float(r.star_sum), r.late) for r in (await session.execute(
        _DRIVER_RATINGS, {"ids": ids, "since": now - RATING_WINDOW, "late": rr.LATE})).all()}
    for d in ids:
        done, cancelled = trips.get(d, (0, 0))
        s = stats_from(done, cancelled, incidents.get(d, 0), model, rated.get(d, (0, 0.0, 0)))
        row = {"n_trips": s.n_trips, "completion_rate": s.completion_rate, "punctuality": s.punctuality,
               "rating": s.rating, "incidents_per_10": s.incidents_per_10,
               "late_cancels_per_10": s.late_cancels_per_10, "ml_p": s.ml_p, "alpha": ds.alpha(s.n_trips),
               "model_version": model.version, "computed_at": now}
        await session.execute(insert(DriverScore).values(driver_id=d, **row)
                              .on_conflict_do_update(index_elements=["driver_id"], set_=row))
    return {"drivers": len(ids), "model": model.version}


async def refresh_riders(session: AsyncSession, now: datetime) -> dict:
    """Nightly rider punctuality (FR14-01, ERD USERS.punctuality_score): drivers' ratings and no-shows, 90 days.
    Riders with no events in the window return to the prior."""
    rows = (await session.execute(_RIDER_EVENTS, {"since": now - RATING_WINDOW, "late": rr.LATE})).all()
    scores = {r.u: rr.rider_punctuality(int(r.rated), int(r.late), int(r.no_shows)) for r in rows}
    for uid, p in scores.items():
        await session.execute(update(User).where(User.id == uid).values(punctuality_score=p))
    prior = rr.rider_punctuality(0, 0, 0)
    q = update(User).where(User.punctuality_score != prior)
    if scores:
        q = q.where(User.id.not_in(list(scores)))
    reset = (await session.execute(q.values(punctuality_score=prior))).rowcount
    return {"riders": len(scores), "reset": reset}


async def rank_candidates(session: AsyncSession, candidates: list[tuple[uuid.UUID, float, float]]) -> list[dict]:
    """candidates: (driver_id, route overlap 0..1, detour metres). Best first. Drivers not yet scored count as new
    (all rule score, default rating and punctuality)."""
    ids = [c[0] for c in candidates]
    stored = {r.driver_id: r for r in (await session.execute(
        select(DriverScore).where(DriverScore.driver_id.in_(ids)))).scalars()}
    new = ds.DriverStats(0, 1.0, ds.DEFAULT_PUNCTUALITY, ds.DEFAULT_RATING, 0.0, 0.0, 0.5)
    out = []
    for driver_id, overlap, detour in candidates:
        r = stored.get(driver_id)
        stats = new if r is None else ds.DriverStats(r.n_trips, r.completion_rate, r.punctuality, r.rating,
                                                       r.incidents_per_10, r.late_cancels_per_10, r.ml_p)
        out.append({"driver_id": str(driver_id), **ds.candidate_score(stats, overlap, detour)})
    return sorted(out, key=lambda c: (-c["score"], c["driver_id"]))


async def count(session: AsyncSession) -> int:
    return (await session.execute(select(func.count()).select_from(DriverScore))).scalar_one()
