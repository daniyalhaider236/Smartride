"""DEAP carpool optimiser (Task-5.1; documentation FR06-01/02, TC-06, Appendix A.2). Pure: no database."""

import random
import uuid

import pytest

from app.domain.matching import ga

SEED = 42  # Appendix A.2 test seed


def ids(prefix, n):
    return [uuid.UUID(int=(prefix << 64) + i) for i in range(n)]


def roster(n_riders=20, n_drivers=5, seats=3, seed=SEED):
    """TC-06 shaped instance: 20 commuters, 5 drivers; each rider feasible for 1-3 drivers."""
    rng = random.Random(seed)
    riders, drivers = ids(1, n_riders), ids(2, n_drivers)
    pairs = []
    for r in riders:
        for d in rng.sample(drivers, rng.randint(1, 3)):
            pairs.append(ga.Pair(r, d, overlap_m=rng.uniform(2_000, 12_000), detour_m=rng.uniform(50, 1_500)))
    return pairs, {d: seats for d in drivers}


def check_plan(pairs, seats, plan):
    feasible = {(p.ride_id, p.driver_id) for p in pairs}
    assert all((r, d) in feasible for r, d in plan.items()), "a rider was put on a non-candidate vehicle"
    for d, cap in seats.items():
        assert sum(1 for v in plan.values() if v == d) <= cap, "vehicle over capacity"


def test_hyperparameters_match_the_documentation():
    assert (ga.POPULATION, ga.GENERATIONS, ga.CROSSOVER_P, ga.MUTATION_P, ga.TOURNAMENT_K) == (100, 50, 0.8, 0.15, 3)
    assert (ga.W_OVERLAP, ga.W_DETOUR, ga.W_EMPTY, ga.PENALTY) == (1.0, 0.5, 0.2, 10_000.0)
    assert ga.MAX_DETOUR_M == 1500.0


def test_plan_respects_capacity_and_candidates():
    pairs, seats = roster()
    result = ga.optimise(pairs, seats, seed=SEED)
    check_plan(pairs, seats, result.plan)
    assert len(result.convergence) == ga.GENERATIONS + 1


def test_same_seed_same_plan():
    pairs, seats = roster()
    assert ga.optimise(pairs, seats, seed=SEED).plan == ga.optimise(pairs, seats, seed=SEED).plan


def test_never_worse_than_the_greedy_baseline():
    pairs, seats = roster()
    result = ga.optimise(pairs, seats, seed=SEED)
    base = ga._Problem(pairs, seats)
    greedy_genes = base.repair([-1] * base.n)
    assert result.fitness >= base.fitness(greedy_genes)


def test_every_rider_with_a_free_feasible_seat_is_placed():
    """Assignment guarantee (ADR-0005, Appendix A.1): enough seats means nobody is left out."""
    pairs, seats = roster(n_riders=12, n_drivers=5, seats=4)
    plan = ga.optimise(pairs, seats, seed=SEED).plan
    assert set(plan) == {p.ride_id for p in pairs}


def test_rider_without_any_candidate_stays_unassigned_and_full_cars_are_respected():
    (a, b, c), (d,) = ids(1, 3), ids(2, 1)
    pairs = [ga.Pair(a, d, 5_000, 100), ga.Pair(b, d, 5_000, 200), ga.Pair(c, d, 5_000, 300)]
    plan = ga.optimise(pairs, {d: 2}, seed=SEED).plan
    assert len(plan) == 2 and plan[a] == d and plan[b] == d  # the two least-detour riders keep the seats


def test_fills_cars_instead_of_spreading_riders():
    """Greedy takes each rider's least-detour car; the GA sees the empty-seat cost and pools them in one car."""
    (r1, r2), (x, y) = ids(1, 2), ids(2, 2)
    pairs = [ga.Pair(r1, x, 6_000, 100), ga.Pair(r1, y, 6_000, 160),
             ga.Pair(r2, y, 6_000, 100), ga.Pair(r2, x, 6_000, 160)]
    seats = {x: 2, y: 2}
    assert ga.measure(pairs, ga.greedy(pairs, seats))["vehicles_used"] == 2
    best = ga.optimise(pairs, seats, seed=SEED)
    assert ga.measure(pairs, best.plan) == {**ga.measure(pairs, best.plan), "riders_assigned": 2, "vehicles_used": 1}


@pytest.mark.parametrize("pairs, seats", [([], {}), ([ga.Pair(uuid.uuid4(), uuid.uuid4(), 1, 1)], {})])
def test_empty_or_seatless_instances(pairs, seats):
    assert ga.optimise(pairs, seats, seed=SEED).plan == {}


def test_global_random_state_is_left_alone():
    pairs, seats = roster()
    random.seed(7)
    expected = random.random()
    random.seed(7)
    ga.optimise(pairs, seats, seed=SEED)
    assert random.random() == expected
