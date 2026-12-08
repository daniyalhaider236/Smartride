"""Nightly jobs (Task-3.6, ADR-0005 timeline, ADR-0006 prototype scope). Times are Asia/Karachi.

20:00 generate tomorrow's rides, 22:00 lock tomorrow (silence means confirmed), 22:15 binding matching run.
Every job opens its own session, commits on success, and on failure records a failed `job_runs` row with
the traceback (SEV-1), so a broken night is visible instead of silent.
"""

import logging
import traceback
import uuid
from datetime import UTC, datetime, timedelta

from app.core.db import get_sessionmaker
from app.db.models import JobRun
from app.domain.commutes.recurrence import local_today
from app.services.commutes import ensure_rides, lock_due_rides
from app.services import driver_scores, noshow, outbox, reassignment, relay, safety
from app.services.matching import run_matching

log = logging.getLogger("smartride.worker")


def _now() -> datetime:
    return datetime.now(UTC)


async def _record_failure(name: str, now: datetime) -> None:
    async with get_sessionmaker()() as session:
        session.add(JobRun(id=uuid.uuid4(), job_name=name, service_date=local_today(now) + timedelta(days=1),
                           status="failed", severity="SEV-1", finished_at=now, traceback=traceback.format_exc()))
        await session.commit()


async def _run(name: str, body, now: datetime | None = None) -> dict | None:
    now = now or _now()
    try:
        async with get_sessionmaker()() as session:
            result = await body(session, now)
            await session.commit()
        log.info("%s ok: %s", name, result)
        await relay_outbox()  # notifications this job queued go out now, after its commit
        return result
    except Exception:
        log.exception("%s failed", name)
        await _record_failure(name, now)
        return None


async def generate_rides(now: datetime | None = None):
    async def body(session, now):
        tomorrow = local_today(now) + timedelta(days=1)
        await ensure_rides(session, None, tomorrow, tomorrow, now)
        reminders = await outbox.confirm_reminders(session, tomorrow)  # FR14-02 20:00 push, sent after commit
        return {"service_date": tomorrow.isoformat(), "reminders_queued": reminders}
    return await _run("generate_rides", body, now)


async def lock_rides(now: datetime | None = None):
    async def body(session, now):
        return {"locked": await lock_due_rides(session, now)}
    return await _run("lock_rides", body, now)


async def nightly_matching(now: datetime | None = None):
    async def body(session, now):
        tomorrow = local_today(now) + timedelta(days=1)
        return await run_matching(session, tomorrow, ["outbound", "return"], now, job_name="matching_nightly")
    return await _run("matching_nightly", body, now)


async def score_drivers(now: datetime | None = None):
    """22:40 PKT, after the binding run: refresh every driver's score inputs (Task-5.3, shadow mode)."""
    async def body(session, now):
        out = await driver_scores.refresh_all(session, now)
        out["riders"] = await driver_scores.refresh_riders(session, now)  # FR14-01 rider punctuality
        return out
    return await _run("score_drivers", body, now)


async def score_noshow(now: datetime | None = None):
    """22:40 PKT, after the binding run: P(no-show) for tomorrow's assigned rides (Task-5.7, FR07-01)."""
    async def body(session, now):
        return await noshow.score_rides(session, local_today(now) + timedelta(days=1), now)
    return await _run("score_noshow", body, now)


async def noshow_tick():
    """Every minute: 60-minute reminders and 15-minute standby pre-alerts (FR07-02/03). Failures are logged; the
    next minute tries again."""
    try:
        async with get_sessionmaker()() as session:
            out = await noshow.tick(session, _now())
            await session.commit()
        if any(out.values()):
            log.info("no-show: %s", out)
            await relay.run_relay()
        return out
    except Exception:
        log.exception("no-show tick failed")
        return None


async def reassign_tick():
    """Every minute: the 45/30/20-minute driver reassignment tiers (Task-5.8, FR08). Failures are logged; the next
    minute tries again."""
    try:
        async with get_sessionmaker()() as session:
            out = await reassignment.tick(session, _now())
            await session.commit()
        if any(out.values()):
            log.info("reassignment: %s", out)
            await relay.run_relay()
        return out
    except Exception:
        log.exception("reassignment tick failed")
        return None


async def relay_outbox():
    """Send committed outbox notifications (Task-3.8). Runs every RELAY_EVERY_S and after each nightly job."""
    try:
        async with get_sessionmaker()() as session:  # SOS not reported safe within 30 s (FR12-03, TC-12 step 5)
            escalated = await safety.escalate_due(session, _now())
        if escalated:
            log.warning("escalated %s SOS alert(s) with no 'I am safe' after 30 s", escalated)
        out = await relay.run_relay()
        if any(out.values()):
            log.info("relay: %s", out)
        return out
    except Exception:
        log.exception("relay pass failed; next pass retries")
        return None


RELAY_EVERY_S = 10

# (job, hour, minute) in Asia/Karachi
SCHEDULE = [(generate_rides, 20, 0), (lock_rides, 22, 0), (nightly_matching, 22, 15), (score_drivers, 22, 40),
            (score_noshow, 22, 41)]
NOSHOW_EVERY_S = 60
REASSIGN_EVERY_S = 60
