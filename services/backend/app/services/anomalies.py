"""Run the corridor anomaly engine on a trip's recent GPS and persist incidents (Task-5.4; FR11-02/03, AIDR-0003).

Called after every accepted GPS upload, inside the upload's transaction: incidents commit together with the fixes and
before any fanout (persist-before-fanout, ADR-0002 §2.3). There is no fanout yet (dispatcher console Task-4.8, push
Task-3.8); they will read `safety_events` rows with status NEW.
Stateless: the check reads stored fixes by device time, so late uploads and server restarts are handled, and each
episode is identified by its first fix, so it is reported once (unique index uq_safety_system_event).
"""

import uuid
from datetime import datetime, timedelta

from sqlalchemy import func, select, text
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.models import SafetyEvent, Trip, TripLocation
from app.domain.safety import corridor as cor
from app.services import outbox

_ROUTE = text("SELECT ST_Y(dp.geom) AS lat, ST_X(dp.geom) AS lng FROM trips t, ST_DumpPoints(t.route_line) dp "
              "WHERE t.id = :trip ORDER BY dp.path")
# Scheduled zones: each active rider's pickup and drop-off for this leg (the return leg runs drop-off -> pickup).
_ZONES = text("""
SELECT ST_Y(p) AS lat, ST_X(p) AS lng FROM (
  SELECT unnest(ARRAY[s.pickup_geom, s.dropoff_geom]) AS p
  FROM trip_members m
  JOIN daily_ride_instances r ON r.id = m.ride_instance_id
  JOIN recurring_subscriptions s ON s.id = r.subscription_id
  WHERE m.trip_id = :trip AND m.status <> 'removed'
) z
""")


async def _fixes(session: AsyncSession, trip_id: uuid.UUID, since: datetime, until: datetime | None) -> list[cor.Fix]:
    loc = TripLocation
    q = select(func.ST_Y(loc.location), func.ST_X(loc.location), loc.event_time, loc.speed_mps).where(
        loc.trip_id == trip_id, loc.event_time >= since)
    if until is not None:
        q = q.where(loc.event_time < until)
    rows = (await session.execute(q.order_by(loc.event_time))).all()
    return [cor.Fix(r[0], r[1], r[2], r[3]) for r in rows]


async def check_trip(session: AsyncSession, trip: Trip, now: datetime) -> list[str]:
    """Evaluate the trip's recent fixes; insert new incidents. Returns the types of incidents created now."""
    route = [(r.lat, r.lng) for r in (await session.execute(_ROUTE, {"trip": trip.id})).all()]
    if len(route) < 2:
        return []
    zones = [route[0], route[-1], *((r.lat, r.lng) for r in (await session.execute(_ZONES, {"trip": trip.id})).all())]
    c = cor.Corridor(route, zones)

    latest = (await session.execute(select(TripLocation.event_time).where(TripLocation.trip_id == trip.id)
                                    .order_by(TripLocation.event_time.desc()).limit(1))).scalar_one_or_none()
    if latest is None:
        return []
    window = timedelta(seconds=cor.WINDOW_S)
    since = latest - window
    fixes = await _fixes(session, trip.id, since, None)
    # Reach back to the true start of an episode that is still going on, so it keeps one identity.
    while cor.starts_mid_episode(c, fixes):
        older = await _fixes(session, trip.id, since - window, since)
        if not older:
            break
        fixes, since = older + fixes, since - window

    created = []
    for a in cor.evaluate(c, fixes):
        res = await session.execute(insert(SafetyEvent).values(
            id=uuid.uuid4(), type=a.type, reporter_id=None, trip_id=trip.id,
            client_event_id=f"{a.type}:{a.episode_start.isoformat()}",
            location=f"SRID=4326;POINT({a.lng} {a.lat})", event_time=a.detected_at, status="NEW",
            evidence={**a.evidence, "episode_start": a.episode_start.isoformat(), "engine": "corridor_v1"},
        ).on_conflict_do_nothing(index_elements=["trip_id", "type", "client_event_id"],
                                 index_where=text("reporter_id IS NULL")).returning(SafetyEvent.id))
        row = res.first()
        if row:
            created.append(a.type)
            # Fanout is queued in the same transaction and sent only after commit (Task-2.7).
            await outbox.safety_alert(session, trip, row[0], a.type, now)
    return created
