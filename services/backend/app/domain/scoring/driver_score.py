"""Hybrid driver score (Task-5.3; documentation FR04-01..03, AIDR-0002 §2.1). Pure: no I/O.

RuleScore (FR04-01, genesis 04 weights), in 0..100, for a driver and one rider's trip:
    100 * (0.40 * route_overlap + 0.30 * (1 - detour / max_detour) + 0.20 * rating / 5 + 0.10 * punctuality)
MLScore = 100 * calibrated P(trip goes well) from the classifier (app/ml/driver_model.py).
Blend (FR04-03): S = a * Rule + (1 - a) * ML with a = max(0.2, 1 - N_trips / 30).
"""

from dataclasses import dataclass

W_OVERLAP, W_DETOUR, W_RATING, W_PUNCTUAL = 0.40, 0.30, 0.20, 0.10
MAX_DETOUR_M = 1500.0  # FR06-01 hard limit; a detour at the limit earns nothing on that term
ALPHA_FLOOR, ALPHA_TRIPS = 0.2, 30
DEFAULT_RATING = 4.5  # until FR14 ratings exist
DEFAULT_PUNCTUALITY = 0.9  # until FR14 pickup punctuality exists


def _clip(x: float, lo: float = 0.0, hi: float = 1.0) -> float:
    return max(lo, min(hi, x))


def rule_score(overlap: float, detour_m: float, rating: float, punctuality: float) -> float:
    """overlap and punctuality are fractions 0..1, rating is 1..5 stars, detour in metres."""
    return 100.0 * (W_OVERLAP * _clip(overlap) + W_DETOUR * (1.0 - _clip(detour_m / MAX_DETOUR_M))
                    + W_RATING * _clip(rating / 5.0) + W_PUNCTUAL * _clip(punctuality))


def alpha(n_trips: int) -> float:
    """1.0 for a new driver, falling linearly to the 0.2 floor at 30 completed trips."""
    return max(ALPHA_FLOOR, 1.0 - n_trips / ALPHA_TRIPS)


def blend(rule: float, ml: float, n_trips: int) -> float:
    a = alpha(n_trips)
    return a * rule + (1.0 - a) * ml


@dataclass(frozen=True)
class DriverStats:
    """Driver-level inputs, refreshed nightly (shadow mode, AIDR-0002 §2.3)."""

    n_trips: int
    completion_rate: float
    punctuality: float
    rating: float
    incidents_per_10: float
    late_cancels_per_10: float
    ml_p: float  # calibrated probability that a trip with this driver goes well


def candidate_score(d: DriverStats, overlap: float, detour_m: float) -> dict:
    """The full hybrid score of one driver for one rider's trip, with its parts (explainable)."""
    rule = rule_score(overlap, detour_m, d.rating, d.punctuality)
    ml = 100.0 * d.ml_p
    return {"score": round(blend(rule, ml, d.n_trips), 2), "rule": round(rule, 2), "ml": round(ml, 2),
            "alpha": round(alpha(d.n_trips), 3)}
