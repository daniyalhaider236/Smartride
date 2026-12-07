"""Run the carpool GA in a separate process under a watchdog (Task-3.7, FR06-04, ADR-0005 §2.3).

The GA gets its own process started with the **spawn** method, so a hang, a crash or a memory blow-up cannot take
the worker (its event loop and database pool) down with it. The caller waits in a thread; the event loop stays free.

Outcomes: a GA `Result`, or `OptimiserFailed` with reason `timeout` (the process was stopped after `timeout_s`),
`crash` (the process died, for example killed by the operating system for memory) or `error` (the GA raised,
including `MemoryError`). The caller then plans with the greedy baseline and logs SEV-2.
"""

import asyncio
import multiprocessing as mp
import time
import uuid

from app.domain.matching import ga

WATCHDOG_S = 120.0  # Appendix A.2: binding run watchdog

# Tests run the GA in-process because spawning costs 1-2 s per call; watchdog tests switch this back on.
ISOLATE = True


class OptimiserFailed(Exception):
    def __init__(self, reason: str, detail: str = ""):
        super().__init__(f"{reason}: {detail}" if detail else reason)
        self.reason = reason
        self.detail = detail


def _optimise(pairs, seats_left, seed):
    return ga.optimise(pairs, seats_left, seed=seed)


OPTIMISE = _optimise  # what the spawned process runs; tests point it at stand-ins


def _child(conn, target, pairs, seats_left, seed) -> None:
    """Runs in the spawned process. Sends ("ok", plan, fitness, convergence) or ("error", text)."""
    try:
        r = target(pairs, seats_left, seed)
        conn.send(("ok", [(str(k), str(v)) for k, v in r.plan.items()], r.fitness, r.convergence))
    except BaseException as exc:  # noqa: BLE001 - report everything, including MemoryError, to the parent
        try:
            conn.send(("error", f"{type(exc).__name__}: {exc}"))
        except Exception:
            pass
    finally:
        conn.close()


def _run_blocking(target, pairs, seats_left, seed, timeout_s: float) -> ga.Result:
    ctx = mp.get_context("spawn")
    parent, child = ctx.Pipe(duplex=False)
    proc = ctx.Process(target=_child, args=(child, target, pairs, seats_left, seed), daemon=True,
                       name="smartride-ga")
    proc.start()
    child.close()  # the parent keeps only its reading end, so a dead child shows up as EOF
    try:
        # Wait in short steps so a process that dies before answering (crash at start-up, killed for memory) is
        # reported at once instead of after the whole watchdog (found on 2026-12-08: a child that could not start
        # was only noticed at 120 s, because a pipe whose writer never started does not report end-of-file).
        deadline = time.monotonic() + timeout_s
        while not parent.poll(0.25):
            if not proc.is_alive() and not parent.poll(0):
                proc.join(5)
                raise OptimiserFailed("crash", f"process exited with code {proc.exitcode} before answering")
            if time.monotonic() >= deadline:
                raise OptimiserFailed("timeout", f"no result after {timeout_s:g} s")
        try:
            msg = parent.recv()
        except EOFError:
            proc.join(5)
            raise OptimiserFailed("crash", f"process exited with code {proc.exitcode}") from None
        if msg[0] == "error":
            raise OptimiserFailed("error", msg[1])
        _, plan, fitness, convergence = msg
        return ga.Result({uuid.UUID(k): uuid.UUID(v) for k, v in plan}, fitness, convergence)
    finally:
        parent.close()
        if proc.is_alive():
            proc.terminate()
            proc.join(5)
            if proc.is_alive():
                proc.kill()
                proc.join(5)


async def run_isolated(pairs: list[ga.Pair], seats_left: dict, seed: int | None, timeout_s: float | None = None,
                       target=None) -> ga.Result:
    """GA result, or OptimiserFailed. `target(pairs, seats_left, seed)` and the timeout are swappable for tests."""
    target = target or OPTIMISE
    timeout_s = WATCHDOG_S if timeout_s is None else timeout_s
    if not ISOLATE and target is _optimise:
        try:
            return _optimise(pairs, seats_left, seed)
        except Exception as exc:
            raise OptimiserFailed("error", f"{type(exc).__name__}: {exc}") from exc
    return await asyncio.to_thread(_run_blocking, target, pairs, seats_left, seed, timeout_s)
