from datetime import UTC, datetime

from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

from app.core import db
from app.core.config import get_settings
from app.worker import jobs
from app.worker.__main__ import build_scheduler


def test_schedule_is_20_22_2215_pkt():
    s = build_scheduler()
    got = {j.id: (str(j.trigger.fields[5]), str(j.trigger.fields[6])) for j in s.get_jobs()
           if j.id not in ("relay_outbox", "noshow_tick", "reassign_tick")}
    assert got == {"generate_rides": ("20", "0"), "lock_rides": ("22", "0"), "nightly_matching": ("22", "15"),
                   "score_drivers": ("22", "40"), "score_noshow": ("22", "41")}
    relay = s.get_job("relay_outbox")  # Task-3.8: outbox relay every 10 s
    assert relay is not None and relay.trigger.interval.total_seconds() == 10
    assert s.get_job("reassign_tick").trigger.interval.total_seconds() == 60  # Task-5.8: FR08 tiers
    assert str(s.timezone) == "Asia/Karachi"


async def test_failed_job_is_recorded(monkeypatch):
    async def boom(*a, **k):
        raise RuntimeError("matcher exploded")
    monkeypatch.setattr(jobs, "run_matching", boom)
    now = datetime(2026, 12, 12, 17, 15, tzinfo=UTC)
    assert await jobs.nightly_matching(now) is None
    e = create_async_engine(get_settings().database_url.get_secret_value())
    async with e.begin() as c:
        row = (await c.execute(text(
            "SELECT status, severity, traceback FROM job_runs WHERE job_name = 'matching_nightly' "
            "AND finished_at = :t"), {"t": now})).one()
        await c.execute(text("DELETE FROM job_runs WHERE job_name = 'matching_nightly' AND finished_at = :t"), {"t": now})
    await e.dispose()
    await db.get_engine().dispose()
    db.get_engine.cache_clear()
    db.get_sessionmaker.cache_clear()
    assert row.status == "failed" and row.severity == "SEV-1" and "matcher exploded" in row.traceback


async def test_lock_job_runs():
    result = await jobs.lock_rides(datetime(2026, 12, 1, 0, 0, tzinfo=UTC))
    await db.get_engine().dispose()
    db.get_engine.cache_clear()
    db.get_sessionmaker.cache_clear()
    assert result is not None and "locked" in result
