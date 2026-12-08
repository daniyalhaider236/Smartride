"""Carpool optimiser: DEAP genetic algorithm, engine `deap_ga_v1` (Task-5.1, AIDR-0001, documentation FR06-01/02).

Pure: no I/O. The caller supplies only candidate pairs that already pass the hard predicates (1.5 km detour from the
driver's route on geography, pickup before drop-off along the route, time window). Hard predicates are never soft
weights (Appendix A.1); anything a chromosome does outside them costs the 10,000 penalty.

Chromosome: one gene per rider; the allele is a vehicle index or -1 for unassigned (AIDR-0001 §2.1).
Fitness (maximised): F = 1.0 * overlap_km - 0.5 * detour_km - 0.2 * empty_seats - 10,000 * violations.
After the search, a deterministic repair pass gives every rider still unassigned a free feasible seat if one exists
(assignment guarantee, ADR-0005 / Appendix A.1). See .heisenberg/artifacts/Task-5.1/design.md.
"""

import random
import uuid
from dataclasses import dataclass, field

from deap import algorithms, base, creator, tools

ENGINE = "deap_ga_v1"
MAX_DETOUR_M = 1500.0  # FR06-01: maximum pickup detour from the driver polyline

# Appendix A.2 hyperparameters.
POPULATION = 100
GENERATIONS = 50
CROSSOVER_P = 0.8
MUTATION_P = 0.15
TOURNAMENT_K = 3
W_OVERLAP, W_DETOUR, W_EMPTY = 1.0, 0.5, 0.2
PENALTY = 10_000.0

if not hasattr(creator, "SmartRideFitness"):
    creator.create("SmartRideFitness", base.Fitness, weights=(1.0,))
    creator.create("SmartRideIndividual", list, fitness=creator.SmartRideFitness)


@dataclass(frozen=True)
class Pair:
    """A feasible (rider ride, driver) candidate with its quality measures, in metres."""

    ride_id: uuid.UUID
    driver_id: uuid.UUID
    overlap_m: float  # length of the rider's trip that runs along the driver's route
    detour_m: float  # distance of pickup and drop-off from the route
    # Rider matching priority 0.5..1 (FR14-01, genesis Q3.13): habitually late riders lose contested seats.
    # 1.0 for new and punctual riders, which leaves fitness and order exactly as before.
    priority: float = 1.0


@dataclass
class Result:
    plan: dict[uuid.UUID, uuid.UUID]  # ride_id -> driver_id
    fitness: float
    convergence: list[float] = field(default_factory=list)  # best fitness per generation, generation 0 first


class _Problem:
    """Index-based view of one matching instance, shared by the GA, the greedy seed and the repair pass."""

    def __init__(self, pairs: list[Pair], seats_left: dict[uuid.UUID, int],
                 weights: tuple[float, float, float] = (W_OVERLAP, W_DETOUR, W_EMPTY)):
        self.w_overlap, self.w_detour, self.w_empty = weights
        self.rides = sorted({p.ride_id for p in pairs}, key=str)
        self.drivers = sorted({p.driver_id for p in pairs if seats_left.get(p.driver_id, 0) > 0}, key=str)
        ri = {r: i for i, r in enumerate(self.rides)}
        vi = {d: j for j, d in enumerate(self.drivers)}
        self.score: dict[tuple[int, int], tuple[float, float]] = {
            (ri[p.ride_id], vi[p.driver_id]): (p.priority * p.overlap_m / 1000.0, p.detour_m / 1000.0)
            for p in pairs if p.driver_id in vi}
        self.prio = [1.0] * len(self.rides)
        for p in pairs:
            self.prio[ri[p.ride_id]] = p.priority
        self.n, self.m = len(self.rides), len(self.drivers)
        self.options = [sorted((j for j in range(self.m) if (i, j) in self.score),
                               key=lambda j, i=i: (self.score[(i, j)][1], j)) for i in range(self.n)]
        self.cap = [seats_left[d] for d in self.drivers]

    def fitness(self, genes: list[int]) -> float:
        load = [0] * self.m
        total, violations = 0.0, 0
        for i, j in enumerate(genes):
            if j < 0:
                continue
            s = self.score.get((i, j))
            if s is None:
                violations += 1  # not a feasible candidate for this rider
                continue
            load[j] += 1
            total += self.w_overlap * s[0] - self.w_detour * s[1]
        for j in range(self.m):
            if load[j] > self.cap[j]:
                violations += load[j] - self.cap[j]
            elif load[j] > 0:
                total -= self.w_empty * (self.cap[j] - load[j])
        return total - PENALTY * violations

    def repair(self, genes: list[int]) -> list[int]:
        """Make a chromosome feasible, then give every unassigned rider the least-detour free seat (deterministic)."""
        genes = [j if j >= 0 and (i, j) in self.score else -1 for i, j in enumerate(genes)]
        load = [0] * self.m
        # Keep riders within capacity, best contribution first; drop the rest back to unassigned.
        for i in sorted((i for i, j in enumerate(genes) if j >= 0),
                        key=lambda i: (-(self.score[(i, genes[i])][0] - self.w_detour * self.score[(i, genes[i])][1]), i)):
            j = genes[i]
            if load[j] < self.cap[j]:
                load[j] += 1
            else:
                genes[i] = -1
        # Hardest riders first (fewest options), each to the least-detour vehicle with a free seat.
        for i in sorted(range(self.n), key=lambda i: (len(self.options[i]), -self.prio[i], i)):
            if genes[i] >= 0:
                continue
            for j in self.options[i]:
                if load[j] < self.cap[j]:
                    genes[i] = j
                    load[j] += 1
                    break
        return genes

    def plan(self, genes: list[int]) -> dict[uuid.UUID, uuid.UUID]:
        return {self.rides[i]: self.drivers[j] for i, j in enumerate(genes) if j >= 0}


def greedy(pairs: list[Pair], seats_left: dict[uuid.UUID, int]) -> dict[uuid.UUID, uuid.UUID]:
    """Deterministic greedy baseline: hardest riders first, least detour (the GA's seed and benchmark baseline)."""
    p = _Problem(pairs, seats_left)
    return p.plan(p.repair([-1] * p.n))


# The documentation's name for the deterministic fallback (FR06-04, UC06) and its engine label.
greedy_baseline_matcher = greedy
GREEDY_ENGINE = "greedy_baseline"


def optimise(pairs: list[Pair], seats_left: dict[uuid.UUID, int], seed: int | None = None,
             population: int = POPULATION, generations: int = GENERATIONS,
             weights: tuple[float, float, float] | None = None) -> Result:
    """Return the best plan found. Never gives a driver more riders than `seats_left` allows.
    `weights` (overlap, detour, empty seats) defaults to the documented 1.0, 0.5, 0.2; other values are for the
    Task-5.2 sensitivity analysis only."""
    p = _Problem(pairs, seats_left, weights or (W_OVERLAP, W_DETOUR, W_EMPTY))
    if p.n == 0 or p.m == 0:
        return Result({}, 0.0)
    greedy_genes = p.repair([-1] * p.n)
    if p.n < 2:  # two-point crossover needs two genes; one rider is solved exactly by the repair pass
        return Result(p.plan(greedy_genes), p.fitness(greedy_genes), [p.fitness(greedy_genes)])

    rng_state = random.getstate()
    if seed is not None:
        random.seed(seed)
    try:
        tb = base.Toolbox()
        tb.register("gene", lambda i: random.choice(p.options[i] + [-1]))
        tb.register("individual", lambda: creator.SmartRideIndividual(tb.gene(i) for i in range(p.n)))
        def evaluate(ind):
            # Repair before scoring (AIDR-0001 §2.2 allows "penalised ... or repaired"): the offspring is made
            # feasible in place, so the search moves through valid rosters instead of discarding most of them.
            ind[:] = p.repair(ind)
            return (p.fitness(ind),)

        tb.register("evaluate", evaluate)
        tb.register("mate", tools.cxTwoPoint)
        tb.register("select", tools.selTournament, tournsize=TOURNAMENT_K)

        def mutate(ind):
            a, b = random.sample(range(p.n), 2)  # swap mutation (Appendix A.2)
            ind[a], ind[b] = ind[b], ind[a]
            for i in range(p.n):  # feasible reset, rate 1/n: brings in alleles the population lacks (design note)
                if random.random() < 1.0 / p.n:
                    ind[i] = random.choice(p.options[i] + [-1])
            return (ind,)

        tb.register("mutate", mutate)
        pop = [tb.individual() for _ in range(population - 1)]
        pop.append(creator.SmartRideIndividual(greedy_genes))  # never start below the baseline
        best = tools.HallOfFame(1)
        stats = tools.Statistics(lambda ind: ind.fitness.values[0])
        stats.register("max", max)
        _, log = algorithms.eaSimple(pop, tb, cxpb=CROSSOVER_P, mutpb=MUTATION_P, ngen=generations,
                                     stats=stats, halloffame=best, verbose=False)
    finally:
        if seed is not None:
            random.setstate(rng_state)
    genes = p.repair(list(best[0]))
    return Result(p.plan(genes), p.fitness(genes), [float(v) for v in log.select("max")])


def measure(pairs: list[Pair], plan: dict[uuid.UUID, uuid.UUID]) -> dict:
    """Quality of a plan: riders placed, total route overlap and mean detour (for TC-06 and Task-5.2)."""
    by_pair = {(x.ride_id, x.driver_id): x for x in pairs}
    used = [by_pair[(r, d)] for r, d in plan.items() if (r, d) in by_pair]
    return {
        "riders_assigned": len(used),
        "vehicles_used": len({x.driver_id for x in used}),
        "overlap_km": round(sum(x.overlap_m for x in used) / 1000.0, 3),
        "mean_detour_km": round(sum(x.detour_m for x in used) / 1000.0 / len(used), 3) if used else 0.0,
    }
