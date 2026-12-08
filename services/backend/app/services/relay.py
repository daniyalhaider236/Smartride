"""Outbox relay (Task-3.8): sends committed outbox rows by push, with retries (ADR-0002 §2.3, FR14-02).

Rows are claimed with FOR UPDATE SKIP LOCKED, so the worker's interval job and the API's after-commit nudge can run at
the same time without sending a row twice. Expired rows are dropped, invalid device tokens deleted, failures retried
with backoff and finally marked `dead`. A recipient with no registered device gets `no_device`.
"""

import asyncio
import logging
from datetime import UTC, datetime, timedelta

from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.adapters.ports import INotificationProvider, ISmsProvider, PushFailed, PushTokenInvalid
from app.core.db import get_sessionmaker
from app.db.models import Outbox, PushToken

log = logging.getLogger("smartride.relay")
BACKOFF = [timedelta(seconds=15), timedelta(minutes=1), timedelta(minutes=5), timedelta(minutes=15)]
BATCH = 50
# Rows are stamped by PostgreSQL's clock and compared with this process's clock; on Windows the two can differ by a
# few milliseconds, so a row stamped "now" is treated as due (shortest retry gap is 15 s, so backoff is unaffected).
CLOCK_TOLERANCE = timedelta(seconds=1)


def default_provider() -> INotificationProvider:
    from app.adapters.fcm_push import FcmPushProvider

    return FcmPushProvider()


PROVIDER_FACTORY = default_provider  # tests swap in a fake
NO_SMS_RECHECK = timedelta(minutes=1)


def default_sms_provider() -> ISmsProvider | None:
    """None until an SMS provider is chosen (owner decision; Task-3.5 design). SMS rows then wait and expire."""
    return None


SMS_FACTORY = default_sms_provider


async def relay_once(session: AsyncSession, provider: INotificationProvider, now: datetime,
                     only_users: set | None = None, sms: ISmsProvider | None = None,
                     only_phones: set | None = None) -> dict:
    """Send what is due. Commits. Returns counts by outcome. `only_users` scopes a pass (tests use it)."""
    q = select(Outbox).where(Outbox.status == "pending", Outbox.next_attempt_at <= now + CLOCK_TOLERANCE)
    if only_users is not None or only_phones is not None:
        q = q.where(Outbox.user_id.in_(only_users or set()) | Outbox.phone.in_(only_phones or set()))
    rows = (await session.execute(q.order_by(Outbox.created_at).limit(BATCH)
                                  .with_for_update(skip_locked=True))).scalars().all()
    counts = {"sent": 0, "no_device": 0, "expired": 0, "retry": 0, "dead": 0}
    for row in rows:
        if row.expires_at is not None and row.expires_at <= now:
            row.status = "expired"
            counts["expired"] += 1
            continue
        if row.channel == "sms":
            await _send_sms(row, sms, now, counts)
            continue
        tokens = (await session.execute(select(PushToken).where(PushToken.user_id == row.user_id))).scalars().all()
        if not tokens:
            row.status = "no_device"
            counts["no_device"] += 1
            continue
        delivered, errors = 0, []
        for t in tokens:
            try:
                await provider.send(t.token, row.title, row.body, {**(row.data or {}), "outbox_id": str(row.id)})
                delivered += 1
            except PushTokenInvalid:
                await session.execute(delete(PushToken).where(PushToken.id == t.id))
            except PushFailed as exc:
                errors.append(str(exc)[:300])
        row.attempts += 1
        if delivered:
            row.status, row.sent_at, row.last_error = "sent", now, None
            counts["sent"] += 1
        elif not errors:  # every token was invalid and is now gone
            row.status = "no_device"
            counts["no_device"] += 1
        elif row.attempts > len(BACKOFF):
            row.status, row.last_error = "dead", errors[-1]
            counts["dead"] += 1
        else:
            row.next_attempt_at, row.last_error = now + BACKOFF[row.attempts - 1], errors[-1]
            counts["retry"] += 1
    await session.commit()
    return counts


async def _send_sms(row: Outbox, sms: ISmsProvider | None, now: datetime, counts: dict) -> None:
    if sms is None:  # no provider yet: keep the text until it expires, look again in a minute
        row.next_attempt_at = now + NO_SMS_RECHECK
        counts.setdefault("sms_waiting", 0)
        counts["sms_waiting"] += 1
        return
    row.attempts += 1
    try:
        await sms.send_sms(row.phone, row.body)
        row.status, row.sent_at, row.last_error = "sent", now, None
        counts["sent"] += 1
    except PushFailed as exc:
        if row.attempts > len(BACKOFF):
            row.status, row.last_error = "dead", str(exc)[:300]
            counts["dead"] += 1
        else:
            row.next_attempt_at, row.last_error = now + BACKOFF[row.attempts - 1], str(exc)[:300]
            counts["retry"] += 1


async def run_relay() -> dict:
    """One relay pass with its own session (worker job and after-commit nudge)."""
    async with get_sessionmaker()() as session:
        return await relay_once(session, PROVIDER_FACTORY(), datetime.now(UTC), sms=SMS_FACTORY())


_tasks: set = set()  # keep nudges alive until they finish


def nudge_if_queued(session: AsyncSession) -> None:
    """Call after commit: if this session queued notifications, send them now instead of waiting for the worker."""
    if session.info.pop("outbox_queued", False):
        nudge()


def nudge() -> None:
    """Send due notifications now (fast path); the worker's interval job is the guaranteed path."""
    async def go():
        try:
            out = await run_relay()
            if any(out.values()):
                log.info("relay nudge: %s", out)
        except Exception:
            log.exception("relay nudge failed; the worker will retry")
    task = asyncio.get_running_loop().create_task(go())
    _tasks.add(task)
    task.add_done_callback(_tasks.discard)
