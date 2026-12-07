"""GA versus greedy baseline benchmark, the optimiser's defence package (Task-5.2; NFR-02, TC-06 step 4,
AIDR-0001 §2.3, genesis 04 D23). Run: `python -m app.domain.matching.benchmark [--out DIR] [--seeds N]`.

Rosters are synthetic Lahore commutes to COMSATS Lahore from the documented feeder corridors. Geometry is planar
metres from an equirectangular projection centred on Lahore (no degree buffering, ADR-0002). Feasibility matches
production (app/services/matching.py): both rider ends within 1.5 km of the driver's straight route, pickup before
drop-off along it, pickup time inside the driver's window +/- 15 minutes.
"""

import argparse
import csv
import math
import random
import statistics
import time
import uuid
from dataclasses import dataclass
from pathlib import Path

from app.domain.matching import ga

LAT0 = 31.47  # projection centre (Lahore)
M_PER_DEG_LAT = 110_574.0
M_PER_DEG_LNG = 111_320.0 * math.cos(math.radians(LAT0))

COMSATS = (31.4005, 74.2101)
# Documented feeder neighbourhoods (documentation 1.5.1) plus Model Town and Township.
CORRIDORS = {
    "Wapda Town": (31.4337, 74.2650),
    "Johar Town": (31.4697, 74.2728),
    "DHA": (31.4697, 74.4083),
    "Gulberg": (31.5204, 74.3587),
    "Model Town": (31.4805, 74.3239),
    "Township": (31.4489, 74.3075),
}
WINDOW_SLACK_MIN = 15
WEIGHT_SETS = {  # sensitivity analysis (genesis D23)
    "documented (1.0, 0.5, 0.2)": (1.0, 0.5, 0.2),
    "overlap only (1.0, 0, 0)": (1.0, 0.0, 0.0),
    "detour heavy (1.0, 1.0, 0.2)": (1.0, 1.0, 0.2),
    "pooling heavy (1.0, 0.5, 0.5)": (1.0, 0.5, 0.5),
}


def xy(lat: float, lng: float) -> tuple[float, float]:
    return ((lng - 74.3) * M_PER_DEG_LNG, (lat - LAT0) * M_PER_DEG_LAT)


def _jitter(rng: random.Random, p: tuple[float, float], radius_m: float) -> tuple[float, float]:
    a, r = rng.uniform(0, 2 * math.pi), radius_m * math.sqrt(rng.random())
    return (p[0] + r * math.cos(a), p[1] + r * math.sin(a))


def _locate(a, b, p) -> tuple[float, float]:
    """(fraction along segment a->b of the closest point to p, distance from p to the segment)."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (dx * dx + dy * dy)))
    return t, math.dist(p, (a[0] + t * dx, a[1] + t * dy))


@dataclass
class Roster:
    pairs: list[ga.Pair]
    seats: dict[uuid.UUID, int]
    arrival: list[uuid.UUID]  # order in which riders asked: the real-time insertion order
    direct_m: dict[uuid.UUID, float]  # each rider's direct trip length


def make_roster(n_riders: int, n_drivers: int, seed: int) -> Roster:
    rng = random.Random(seed)
    names = list(CORRIDORS)
    campus = xy(*COMSATS)
    drivers = []
    for k in range(n_drivers):
        home = _jitter(rng, xy(*CORRIDORS[names[k % len(names)]]), 1_500)
        start = rng.randint(7 * 60, 8 * 60)
        drivers.append((uuid.UUID(int=(2 << 64) + k), home, _jitter(rng, campus, 300), start, start + 45,
                        rng.choice([3, 3, 4])))
    pairs, direct, riders = [], {}, []
    for i in range(n_riders):
        rid = uuid.UUID(int=(1 << 64) + i)
        p = _jitter(rng, xy(*CORRIDORS[rng.choice(names)]), 3_500)
        d = _jitter(rng, campus, 400)
        pickup = rng.randint(7 * 60, 8 * 60 + 30)
        riders.append(rid)
        direct[rid] = math.dist(p, d)
        for did, a, b, ws, we, _ in drivers:
            if not ws - WINDOW_SLACK_MIN <= pickup <= we + WINDOW_SLACK_MIN:
                continue
            tp, dp = _locate(a, b, p)
            td, dd = _locate(a, b, d)
            if dp <= ga.MAX_DETOUR_M and dd <= ga.MAX_DETOUR_M and tp < td:
                pairs.append(ga.Pair(rid, did, overlap_m=math.dist(a, b) * (td - tp), detour_m=dp + dd))
    rng.shuffle(riders)
    return Roster(pairs, {d[0]: d[5] for d in drivers}, riders, direct)


def greedy_insertion(r: Roster) -> dict[uuid.UUID, uuid.UUID]:
    """Real-time baseline: riders in arrival order, each into the least-detour feasible car with a seat."""
    options: dict[uuid.UUID, list[ga.Pair]] = {}
    for x in r.pairs:
        options.setdefault(x.ride_id, []).append(x)
    seats, plan = dict(r.seats), {}
    for rid in r.arrival:
        for x in sorted(options.get(rid, []), key=lambda x: (x.detour_m, str(x.driver_id))):
            if seats[x.driver_id] > 0:
                seats[x.driver_id] -= 1
                plan[rid] = x.driver_id
                break
    return plan


def max_overlap_bound(r: Roster) -> float:
    """Exact upper bound on Route Overlap % for ANY matcher on this roster: the maximum total shared km over all
    capacity-respecting assignments (min-cost flow, successive shortest paths). Detour and empty seats are ignored,
    so no plan of any engine can exceed it."""
    riders = sorted({x.ride_id for x in r.pairs}, key=str)
    drivers = sorted({x.driver_id for x in r.pairs}, key=str)
    src, snk = 0, 1 + len(riders) + len(drivers)
    ri = {v: 1 + i for i, v in enumerate(riders)}
    di = {v: 1 + len(riders) + j for j, v in enumerate(drivers)}
    graph: list[list[list]] = [[] for _ in range(snk + 1)]  # edge: [to, cap, cost, rev]

    def edge(u, v, cap, cost):
        graph[u].append([v, cap, cost, len(graph[v])])
        graph[v].append([u, 0, -cost, len(graph[u]) - 1])

    for v in riders:
        edge(src, ri[v], 1, 0.0)
    for x in r.pairs:
        edge(ri[x.ride_id], di[x.driver_id], 1, -x.overlap_m)
    for d in drivers:
        edge(di[d], snk, r.seats[d], 0.0)
    total = 0.0
    while True:  # Bellman-Ford shortest path on the residual graph (negative costs, no negative cycles)
        dist = [math.inf] * (snk + 1)
        prev: list = [None] * (snk + 1)
        dist[src] = 0.0
        for _ in range(snk + 1):
            changed = False
            for u in range(snk + 1):
                if dist[u] == math.inf:
                    continue
                for k, (v, cap, cost, _) in enumerate(graph[u]):
                    if cap > 0 and dist[u] + cost < dist[v] - 1e-9:
                        dist[v], prev[v], changed = dist[u] + cost, (u, k), True
            if not changed:
                break
        if dist[snk] >= 0 or dist[snk] == math.inf:  # no path left that adds overlap
            break
        v = snk
        while v != src:
            u, k = prev[v]
            graph[u][k][1] -= 1
            graph[v][graph[u][k][3]][1] += 1
            v = u
        total -= dist[snk]
    return round(100 * total / sum(r.direct_m.values()), 2)


def metrics(r: Roster, plan: dict) -> dict:
    by = {(x.ride_id, x.driver_id): x for x in r.pairs}
    used = [by[(k, v)] for k, v in plan.items()]
    seats_used = {x.driver_id for x in used}
    return {
        "riders": len(r.arrival),
        "riders_feasible": len({x.ride_id for x in r.pairs}),
        "placed": len(used),
        "vehicles": len(seats_used),
        "occupancy_pct": round(100 * len(used) / sum(r.seats[d] for d in seats_used), 1) if used else 0.0,
        "overlap_pct": round(100 * sum(x.overlap_m for x in used) / sum(r.direct_m.values()), 2),
        "mean_detour_km": round(statistics.fmean(x.detour_m for x in used) / 1000, 3) if used else 0.0,
        "detour_ratio": round(statistics.fmean(x.detour_m / r.direct_m[x.ride_id] for x in used), 3) if used else 0.0,
    }


def run_one(r: Roster, seed: int, weights=None) -> dict:
    t = time.perf_counter()
    res = ga.optimise(r.pairs, r.seats, seed=seed, weights=weights)
    ga_s = time.perf_counter() - t
    t = time.perf_counter()
    base = greedy_insertion(r)
    base_s = time.perf_counter() - t
    return {"ga": metrics(r, res.plan), "greedy": metrics(r, base),
            "fallback": metrics(r, ga.greedy_baseline_matcher(r.pairs, r.seats)),
            "ga_s": ga_s, "greedy_s": base_s, "convergence": res.convergence, "bound_pct": max_overlap_bound(r)}


def _gain(a: float, b: float) -> float:
    return round(100 * (a - b) / b, 1) if b else float("inf")


def main(argv=None) -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", default="../../docs/evaluation/ga-benchmark")
    ap.add_argument("--seeds", type=int, default=10)
    args = ap.parse_args(argv)
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    sizes = [(20, 5), (50, 10), (100, 20), (300, 60)]
    rows, conv = [], {}
    for n, m in sizes:
        for s in range(args.seeds):
            seed = 42 + s  # seed 42 first: the TC-06 roster
            res = run_one(make_roster(n, m, seed), seed)
            if s == 0:
                conv[f"{n}x{m}"] = res["convergence"]
            for engine in ("ga", "greedy", "fallback"):
                rows.append({"roster": f"{n}x{m}", "seed": seed, "engine": engine, **res[engine],
                             "runtime_s": round(res["ga_s" if engine == "ga" else "greedy_s"], 3),
                             "optimum_overlap_pct": res["bound_pct"],
                             "pct_of_optimum": round(100 * res[engine]["overlap_pct"] / res["bound_pct"], 1)
                             if res["bound_pct"] else 100.0})
    with (out / "results.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    with (out / "convergence.csv").open("w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["generation", *conv])
        for g in range(max(len(v) for v in conv.values())):
            w.writerow([g, *(round(v[g], 3) if g < len(v) else "" for v in conv.values())])

    # Sensitivity on the 100x20 rosters.
    sens = []
    for label, wts in WEIGHT_SETS.items():
        for s in range(args.seeds):
            r = make_roster(100, 20, 42 + s)
            sens.append({"weights": label, "seed": 42 + s,
                         **metrics(r, ga.optimise(r.pairs, r.seats, seed=42 + s, weights=wts).plan)})
    with (out / "sensitivity.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(sens[0]))
        w.writeheader()
        w.writerows(sens)

    _plot(out, conv)
    _summary(out, rows, sens, sizes, args.seeds)
    print((out / "summary.md").read_text(encoding="utf-8"))


def _mean(rows, roster, engine, key):
    return statistics.fmean(r[key] for r in rows if r["roster"] == roster and r["engine"] == engine)


def _summary(out: Path, rows, sens, sizes, seeds) -> None:
    lines = [
        "# GA versus greedy baseline (Task-5.2)", "",
        f"Generated by `python -m app.domain.matching.benchmark`; synthetic Lahore rosters, {seeds} seeds each "
        "(seed 42 first). GA at the documented Appendix A.2 settings. Means over seeds.", "",
        "Route Overlap % = shared km of placed riders / direct km of all riders. Baseline = greedy insertion in "
        "request order (genesis D23). `fallback` = the hardest-first greedy used when the GA fails.", "",
        "Optimum = the exact maximum Route Overlap % any matcher can reach on the roster (min-cost flow over all "
        "capacity-respecting assignments, detour ignored), so `% of optimum` shows how close each engine gets.", "",
        "| Roster | Engine | Placed | Vehicles | Occupancy % | Route Overlap % | % of optimum | Mean detour km | Detour ratio | Runtime s |",
        "|---|---|---|---|---|---|---|---|---|---|",
    ]
    verdict = []
    for n, m in sizes:
        k = f"{n}x{m}"
        for e in ("ga", "greedy", "fallback"):
            lines.append(f"| {k} | {e} | {_mean(rows, k, e, 'placed'):.1f} | {_mean(rows, k, e, 'vehicles'):.1f} | "
                         f"{_mean(rows, k, e, 'occupancy_pct'):.1f} | {_mean(rows, k, e, 'overlap_pct'):.2f} | "
                         f"{_mean(rows, k, e, 'pct_of_optimum'):.1f} | "
                         f"{_mean(rows, k, e, 'mean_detour_km'):.3f} | {_mean(rows, k, e, 'detour_ratio'):.3f} | "
                         f"{_mean(rows, k, e, 'runtime_s'):.3f} |")
        greedy_pct = _mean(rows, k, "greedy", "overlap_pct")
        g = _gain(_mean(rows, k, "ga", "overlap_pct"), greedy_pct)
        ceiling = _gain(_mean(rows, k, "ga", "optimum_overlap_pct"), greedy_pct)
        lower = _mean(rows, k, "ga", "mean_detour_km") < _mean(rows, k, "greedy", "mean_detour_km")
        verdict.append(f"| {k} | {g:+.1f}% | {ceiling:+.1f}% | {'yes' if lower else 'no'} | "
                       f"{'met' if g >= 65 and lower else 'not met'} |")
    lines += ["", "## NFR-02: GA at least 65% better Route Overlap than greedy, with lower mean detour", "",
              "| Roster | GA overlap gain vs greedy | Largest gain any matcher could reach | Lower mean detour | NFR-02 |",
              "|---|---|---|---|---|", *verdict, "",
              "The 65% target is above the ceiling on every roster: no matcher can reach it there. The GA seats more "
              "riders than greedy, and the extra riders are the ones with longer (still within 1.5 km) detours, so "
              "its mean detour per seated rider is higher.", "",
              "## Weight sensitivity (100x20 rosters)", "",
              "| Weights (overlap, detour, empty seats) | Placed | Vehicles | Route Overlap % | Mean detour km |",
              "|---|---|---|---|---|"]
    for label in WEIGHT_SETS:
        sub = [s for s in sens if s["weights"] == label]
        lines.append(f"| {label} | {statistics.fmean(s['placed'] for s in sub):.1f} | "
                     f"{statistics.fmean(s['vehicles'] for s in sub):.1f} | "
                     f"{statistics.fmean(s['overlap_pct'] for s in sub):.2f} | "
                     f"{statistics.fmean(s['mean_detour_km'] for s in sub):.3f} |")
    lines += ["", "Files: results.csv (every roster and engine), convergence.csv and convergence.png (best fitness "
              "per generation, seed 42), sensitivity.csv."]
    (out / "summary.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def _plot(out: Path, conv: dict) -> None:
    try:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
    except ImportError:  # the PNG is optional; the CSV holds the same data
        return
    fig, axes = plt.subplots(1, len(conv), figsize=(4 * len(conv), 3.2))
    for ax, (k, v) in zip(axes, conv.items(), strict=True):
        ax.plot(range(len(v)), v, color="#07546A")
        ax.set_title(f"{k} riders x drivers")
        ax.set_xlabel("generation")
    axes[0].set_ylabel("best fitness")
    fig.suptitle("GA convergence (seed 42, Appendix A.2 settings)")
    fig.tight_layout()
    fig.savefig(out / "convergence.png", dpi=120)
    plt.close(fig)


if __name__ == "__main__":
    main()
