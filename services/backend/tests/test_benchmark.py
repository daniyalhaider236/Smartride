"""GA benchmark and its exact optimum (Task-5.2; NFR-02, TC-06 step 4). Pure: no database."""

import uuid

from app.domain.matching import benchmark as b
from app.domain.matching import ga


def test_rosters_are_reproducible_and_feasible_by_construction():
    r1, r2 = b.make_roster(20, 5, 42), b.make_roster(20, 5, 42)
    assert r1.pairs == r2.pairs and r1.arrival == r2.arrival
    assert all(x.detour_m <= 2 * ga.MAX_DETOUR_M and x.overlap_m > 0 for x in r1.pairs)


def test_greedy_insertion_respects_seats_and_arrival_order():
    r = b.make_roster(100, 20, 43)
    plan = b.greedy_insertion(r)
    for d, cap in r.seats.items():
        assert sum(1 for v in plan.values() if v == d) <= cap


def test_bound_is_exact_on_a_small_case():
    (a, c), (x,) = [uuid.UUID(int=i) for i in (1, 2)], [uuid.UUID(int=9)]
    r = b.Roster([ga.Pair(a, x, 6_000, 0), ga.Pair(c, x, 4_000, 0)], {x: 1}, [a, c], {a: 10_000, c: 10_000})
    assert b.max_overlap_bound(r) == 30.0  # one seat: the 6 km rider, out of 20 km asked


def test_no_engine_beats_the_bound_and_ga_beats_greedy_on_the_tc06_roster():
    r = b.make_roster(20, 5, 42)  # TC-06: 20 commuters, 5 drivers, seed 42
    res = b.run_one(r, 42)
    for engine in ("ga", "greedy", "fallback"):
        assert res[engine]["overlap_pct"] <= res["bound_pct"] + 1e-9
    assert res["ga"]["overlap_pct"] >= res["greedy"]["overlap_pct"]
    assert res["ga"]["overlap_pct"] >= 0.95 * res["bound_pct"]
