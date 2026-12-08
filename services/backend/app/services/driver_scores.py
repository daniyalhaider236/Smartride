"""Nightly driver scoring in shadow mode, and fast candidate ranking (Task-5.3; FR04, AIDR-0002 §2.3, NFR-01).

`refresh_all` (worker, 22:40 PKT after the binding run) recomputes every driver's inputs from real trips and safety
events and stores them with the calibrated model probability. Ratings and pickup punctuality do not exist until FR14;
until then they use the stated defaults (4.5 stars, 0.9). `rank_candidates` only reads the stored rows: no model runs
on the request path.
"""

import uuid
from datetime import datetime, timedelta

from sqlalchemy import func, select, text
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.models import DriverProfile, DriverScore
from app.domain.scoring import driver_score as ds
from app.ml import driver_model

INCIDENT_WINDOW = timedelta(days=90)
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


def stats_from(completed: int, cancelled: int, incidents: int, model) -> ds.DriverStats:
    n = completed
    completion = completed / (completed + cancelled) if completed + cancelled else 1.0
    per10 = incidents / max(n, 1) * 10
    x = driver_model.features(n, completion, ds.DEFAULT_PUNCTUALITY, ds.DEFAULT_RATING, per10, 0.0)
    return ds.DriverStats(n, completion, ds.DEFAULT_PUNCTUALITY, ds.DEFAULT_RATING, per10, 0.0, model.predict(x))


async def refresh_all(session: AsyncSession, now: datetime, only: list[uuid.UUID] | None = None) -> dict:
    """`only` limits the refresh to some drivers (tests)."""
    model = driver_model.load()
    q = select(DriverProfile.user_id)
    ids = list((await session.execute(q.where(DriverProfile.user_id.in_(only)) if only is not None else q)).scalars())
    if not ids:
        return {"drivers": 0}
    trips = {r.driver_id: (r.completed, r.cancelled) for r in (await session.execute(_TRIPS, {"ids": ids})).all()}
    incidents = dict((await session.execute(_INCIDENTS, {"ids": ids, "since": now - INCIDENT_WINDOW})).all())
    for d in ids:
        done, cancelled = trips.get(d, (0, 0))
        s = stats_from(done, cancelled, incidents.get(d, 0), model)
        row = {"n_trips": s.n_trips, "completion_rate": s.completion_rate, "punctuality": s.punctuality,
               "rating": s.rating, "incidents_per_10": s.incidents_per_10,
               "late_cancels_per_10": s.late_cancels_per_10, "ml_p": s.ml_p, "alpha": ds.alpha(s.n_trips),
               "model_version": model.version, "computed_at": now}
        await session.execute(insert(DriverScore).values(driver_id=d, **row)
                              .on_conflict_do_update(index_elements=["driver_id"], set_=row))
    return {"drivers": len(ids), "model": model.version}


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
