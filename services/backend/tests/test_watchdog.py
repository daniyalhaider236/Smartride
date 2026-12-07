"""GA watchdog and greedy fallback (Task-3.7; documentation FR06-04, UC06 alternative path, TC-06 step 3).

These tests start real spawned processes, so each takes a second or two on Windows."""

import os
import time
import uuid

import pytest

from tests.test_ga import SEED, roster
from tests.test_matching import (  # noqa: F401 - the autouse guard keeps these tests off real data
    ON_ROUTE, SAT_MORNING, make_driver, make_rider, run, sunday_is_free_of_real_data)

from app.domain.matching import ga
from app.services import optimiser_runner as runner


# Stand-ins for the GA, run inside the spawned process (module level so spawn can import them).
def sleepy(pairs, seats, seed):
    time.sleep(60)


def raises(pairs, seats, seed):
    raise RuntimeError("chromosome exploded")


def out_of_memory(pairs, seats, seed):
    raise MemoryError("cannot allocate population")


def killed(pairs, seats, seed):
    os._exit(137)  # what an operating-system out-of-memory kill looks like to the parent


@pytest.fixture
def isolated(monkeypatch):
    monkeypatch.setattr(runner, "ISOLATE", True)


async def test_ga_runs_in_a_spawned_process_and_returns_the_same_plan(isolated):
    pairs, seats = roster()
    got = await runner.run_isolated(pairs, seats, SEED)
    assert got.plan == ga.optimise(pairs, seats, seed=SEED).plan
    assert all(isinstance(k, uuid.UUID) for k in got.plan)


@pytest.mark.parametrize("target, reason", [(raises, "error"), (out_of_memory, "error"), (killed, "crash")])
async def test_failures_are_reported_with_a_reason(isolated, target, reason):
    pairs, seats = roster()
    with pytest.raises(runner.OptimiserFailed) as err:
        await runner.run_isolated(pairs, seats, SEED, target=target)
    assert err.value.reason == reason
    if target is out_of_memory:
        assert "MemoryError" in err.value.detail


async def test_a_hung_ga_is_stopped_at_the_watchdog(isolated):
    pairs, seats = roster()
    started = time.monotonic()
    with pytest.raises(runner.OptimiserFailed) as err:
        await runner.run_isolated(pairs, seats, SEED, timeout_s=3, target=sleepy)
    assert err.value.reason == "timeout"
    assert time.monotonic() - started < 20  # stopped, not waited out


async def test_timeout_in_a_matching_run_commits_the_greedy_roster_as_sev2(client, at, firebase_token, isolated,
                                                                         monkeypatch):
    """TC-06 step 3: the roster still commits through greedy_baseline_matcher and the run is SEV-2."""
    from sqlalchemy import text
    from sqlalchemy.ext.asyncio import create_async_engine

    from app.core.config import get_settings

    monkeypatch.setattr(runner, "OPTIMISE", sleepy)
    monkeypatch.setattr(runner, "WATCHDOG_S", 3)
    at(SAT_MORNING)
    driver = await make_driver(client, firebase_token, "Bilal Ahmed", seats=2)
    await make_rider(client, firebase_token, "Ayesha Khan", ON_ROUTE)
    await make_rider(client, firebase_token, "Sara Ali", ON_ROUTE, time="07:50")
    s = await run(client, driver)
    assert s["engine"] == "greedy_baseline" and s["riders_assigned"] == 2
    assert s["legs"]["outbound"] == {"engine": "greedy_baseline", "fallback": True, "reason": "timeout"}
    engine = create_async_engine(get_settings().database_url.get_secret_value())
    async with engine.connect() as conn:
        sev = (await conn.execute(text("SELECT severity FROM job_runs WHERE summary->'legs'->'outbound'->>'reason' "
                                       "= 'timeout' ORDER BY started_at DESC LIMIT 1"))).scalar_one()
    await engine.dispose()
    assert sev == "SEV-2"


async def test_a_process_that_dies_at_once_is_reported_without_waiting_for_the_watchdog(isolated):
    """Regression (2026-12-08): a child that dies before answering must not cost the whole 120 s."""
    pairs, seats = roster()
    started = time.monotonic()
    with pytest.raises(runner.OptimiserFailed) as err:
        await runner.run_isolated(pairs, seats, SEED, timeout_s=60, target=killed)
    assert err.value.reason == "crash" and time.monotonic() - started < 20
