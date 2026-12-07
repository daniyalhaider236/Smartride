"""Simulated deviation and stop scenarios for the corridor engine (Task-5.4; TC-11 step 5, NFR-02 >= 95% accuracy).
Run: `python -m app.domain.safety.scenarios [--out DIR] [--per-kind N]`.

Each scenario is a seeded drive along a real Lahore commute (DHA Phase 5 to COMSATS Lahore) with GPS jitter
(+/-15 m moving, +/-5 m parked), uneven upload cadence (2-5 s) and, in half the drives, no device speed so the engine
must derive it. The label is what a dispatcher should see; the engine's output is compared per alert type.
"""

import argparse
import csv
import math
import random
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from pathlib import Path

from app.domain.safety import corridor as cor

ROUTE = [(31.4697, 74.4083), (31.4005, 74.2101)]  # DHA Phase 5 -> COMSATS Lahore (test fixtures DHA, COMSATS)
START = datetime(2026, 12, 14, 2, 30, tzinfo=UTC)  # Monday 07:30 PKT

# kind -> (expected alerts, description)
KINDS = {
    "normal": (set(), "drives the route with +/-15 m jitter"),
    "detour": ({cor.DEVIATION}, "leaves the route 0.4-1.5 km for 90-240 s"),
    "short_excursion": (set(), "leaves the route 0.4 km for 20-45 s, then returns"),
    "corridor_edge": (set(), "drives 180-260 m beside the route the whole way"),
    "traffic_stop": (set(), "stands still on the route for 60-240 s"),
    "long_stop": ({cor.STOP}, "stands still on the route for 360-600 s away from any zone"),
    "pickup_wait": (set(), "waits 360-600 s at a rider's pickup point"),
    "detour_and_stop": ({cor.DEVIATION, cor.STOP}, "leaves the route 0.8 km and stops there 360-600 s"),
    # Borderline cases, close to each threshold.
    "borderline_detour": ({cor.DEVIATION}, "leaves the route by 350 m for only 65-80 s"),
    "edge_jitter": (set(), "drives 285-295 m beside the route; jitter crosses the 300 m line"),
    "borderline_stop": ({cor.STOP}, "stands still on the route for 310-340 s away from any zone"),
}


@dataclass
class Scenario:
    kind: str
    seed: int
    expected: set
    fixes: list
    zones: list


def _corridor_frame():
    return cor.Corridor(ROUTE)


def _latlng(c: cor.Corridor, x: float, y: float) -> tuple[float, float]:
    return (y / 110_574.0 + c.lat0, x / c._k + c.lng0)


def make(kind: str, seed: int) -> Scenario:
    rng = random.Random(seed)
    c = _corridor_frame()
    a, b = c.route[0], c.route[1]
    length = math.dist(a, b)
    ux, uy = (b[0] - a[0]) / length, (b[1] - a[1]) / length  # along the route
    nx, ny = -uy, ux  # perpendicular
    speed = rng.uniform(8, 14)
    with_speed = rng.random() < 0.5
    fixes, t, s = [], START, 0.0  # s = metres along the route

    def emit(along, off, moving, mps):
        jit = 15.0 if moving else 5.0
        r, ang = jit * math.sqrt(rng.random()), rng.uniform(0, 2 * math.pi)
        x = a[0] + ux * along + nx * off + r * math.cos(ang)
        y = a[1] + uy * along + ny * off + r * math.sin(ang)
        lat, lng = _latlng(c, x, y)
        dev_speed = max(0.0, mps + rng.uniform(-0.3, 0.3)) if with_speed else None
        fixes.append(cor.Fix(lat, lng, t, dev_speed))

    def step():
        return rng.uniform(2, 5)

    def drive(seconds, off=0.0, ramp=0.0):
        nonlocal t, s
        end = t + timedelta(seconds=seconds)
        while t < end:
            dt = step()
            t += timedelta(seconds=dt)
            s = min(s + speed * dt, length)
            emit(s, off, True, speed)

    def stay(seconds, off=0.0):
        nonlocal t
        end = t + timedelta(seconds=seconds)
        while t < end:
            t += timedelta(seconds=step())
            emit(s, off, False, 0.0)

    zones = []
    if kind == "normal":
        drive(600)
    elif kind == "detour":
        drive(240)
        drive(rng.uniform(90, 240), off=rng.uniform(400, 1500))
        drive(240)
    elif kind == "short_excursion":
        drive(240)
        drive(rng.uniform(20, 45), off=400)
        drive(240)
    elif kind == "corridor_edge":
        drive(600, off=rng.choice([-1, 1]) * rng.uniform(180, 260))
    elif kind == "traffic_stop":
        drive(240)
        stay(rng.uniform(60, 240))
        drive(240)
    elif kind == "long_stop":
        drive(240)
        stay(rng.uniform(360, 600))
        drive(240)
    elif kind == "pickup_wait":
        drive(240)
        zones.append(_latlng(c, a[0] + ux * s, a[1] + uy * s))  # the rider's pickup is right here
        stay(rng.uniform(360, 600))
        drive(240)
    elif kind == "detour_and_stop":
        drive(240)
        drive(60, off=800)
        stay(rng.uniform(360, 600), off=800)
        drive(240)
    elif kind == "borderline_detour":
        drive(240)
        drive(rng.uniform(65, 80), off=350)
        drive(240)
    elif kind == "edge_jitter":
        drive(600, off=rng.choice([-1, 1]) * rng.uniform(285, 295))
    elif kind == "borderline_stop":
        drive(240)
        stay(rng.uniform(310, 340))
        drive(240)
    return Scenario(kind, seed, KINDS[kind][0], fixes, zones)


def run(per_kind: int = 25, base_seed: int = 42) -> list[dict]:
    rows = []
    for k, kind in enumerate(KINDS):
        for n in range(per_kind):
            sc = make(kind, base_seed + 1000 * k + n)
            c = cor.Corridor(ROUTE, [ROUTE[0], ROUTE[-1], *sc.zones])
            got = {a.type for a in cor.evaluate(c, sc.fixes)}
            rows.append({"kind": kind, "seed": sc.seed, "fixes": len(sc.fixes),
                         "expected": "+".join(sorted(sc.expected)) or "none", "got": "+".join(sorted(got)) or "none",
                         "correct": got == sc.expected,
                         **{f"{t}_expected": t in sc.expected for t in (cor.DEVIATION, cor.STOP)},
                         **{f"{t}_got": t in got for t in (cor.DEVIATION, cor.STOP)}})
    return rows


def confusion(rows: list[dict], t: str) -> dict:
    tp = sum(r[f"{t}_expected"] and r[f"{t}_got"] for r in rows)
    fp = sum((not r[f"{t}_expected"]) and r[f"{t}_got"] for r in rows)
    fn = sum(r[f"{t}_expected"] and not r[f"{t}_got"] for r in rows)
    tn = len(rows) - tp - fp - fn
    return {"tp": tp, "fp": fp, "fn": fn, "tn": tn, "accuracy": round(100 * (tp + tn) / len(rows), 1)}


def main(argv=None) -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", default="../../docs/evaluation/anomaly-detection")
    ap.add_argument("--per-kind", type=int, default=25)
    args = ap.parse_args(argv)
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    rows = run(args.per_kind)
    with (out / "results.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    overall = round(100 * sum(r["correct"] for r in rows) / len(rows), 1)
    lines = ["# Corridor anomaly engine: simulated scenarios (Task-5.4, TC-11 step 5)", "",
             f"Generated by `python -m app.domain.safety.scenarios`: {len(rows)} seeded drives on DHA Phase 5 -> "
             "COMSATS Lahore, GPS jitter +/-15 m (5 m parked), cadence 2-5 s, half without device speed. "
             f"Rules: {cor.CORRIDOR_M:g} m corridor, {cor.DEVIATION_S:g} s outside; below 3 km/h for "
             f"{cor.STOP_S:g} s outside {cor.ZONE_M:g} m zones.", "",
             f"**Scenario accuracy (every expected alert and no other): {overall}%** (NFR-02 target: at least 95%)", "",
             "| Alert | True positive | False positive | False negative | True negative | Accuracy |",
             "|---|---|---|---|---|---|"]
    for t in (cor.DEVIATION, cor.STOP):
        m = confusion(rows, t)
        lines.append(f"| {t} | {m['tp']} | {m['fp']} | {m['fn']} | {m['tn']} | {m['accuracy']}% |")
    lines += ["", "| Scenario | What happens | Expected | Correct |", "|---|---|---|---|"]
    for kind, (exp, desc) in KINDS.items():
        sub = [r for r in rows if r["kind"] == kind]
        lines.append(f"| {kind} | {desc} | {'+'.join(sorted(exp)) or 'no alert'} | "
                     f"{sum(r['correct'] for r in sub)}/{len(sub)} |")
    lines += ["", "results.csv lists every drive with its seed, so any miss can be replayed."]
    (out / "summary.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print((out / "summary.md").read_text(encoding="utf-8"))


if __name__ == "__main__":
    main()
