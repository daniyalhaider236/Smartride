"""Run the worker: `python -m app.worker`. Separate process from the API (ADR-0005)."""

import asyncio
import logging

from apscheduler.schedulers.asyncio import AsyncIOScheduler
from apscheduler.triggers.cron import CronTrigger
from apscheduler.triggers.interval import IntervalTrigger

from app.domain.commutes.recurrence import PKT
from app.worker.jobs import (NOSHOW_EVERY_S, REASSIGN_EVERY_S, RELAY_EVERY_S, SCHEDULE, noshow_tick, reassign_tick,
                             relay_outbox)


def build_scheduler() -> AsyncIOScheduler:
    scheduler = AsyncIOScheduler(timezone=PKT)
    for job, hour, minute in SCHEDULE:
        scheduler.add_job(job, CronTrigger(hour=hour, minute=minute, timezone=PKT), id=job.__name__,
                          misfire_grace_time=15 * 60, coalesce=True, max_instances=1)
    scheduler.add_job(relay_outbox, IntervalTrigger(seconds=RELAY_EVERY_S), id="relay_outbox",
                      coalesce=True, max_instances=1)
    scheduler.add_job(noshow_tick, IntervalTrigger(seconds=NOSHOW_EVERY_S), id="noshow_tick",
                      coalesce=True, max_instances=1)
    scheduler.add_job(reassign_tick, IntervalTrigger(seconds=REASSIGN_EVERY_S), id="reassign_tick",
                      coalesce=True, max_instances=1)
    return scheduler


async def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s %(message)s")
    scheduler = build_scheduler()
    scheduler.start()
    for j in scheduler.get_jobs():
        logging.getLogger("smartride.worker").info("scheduled %s next at %s", j.id, j.next_run_time)
    await asyncio.Event().wait()


if __name__ == "__main__":
    asyncio.run(main())
