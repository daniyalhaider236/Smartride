"""Market-Fair baseline and bid deviation (Task-2.6; documentation FR09-01/02, genesis Q3.5, Q1.11). Pure: no I/O.

    base fuel   = distance_km * litres_per_100km(engine_cc) / 100 * fuel_price
    fair range  = 1.2x .. 1.5x base fuel      (the ratios of the Q3.5 example: 380/320, 480/320)
    Market-Fair = 1.35x base fuel             (midpoint of the range)
    flagged     = |bid - Market-Fair| / Market-Fair > 30 %                       (Q1.11)

The consumption bands and the fuel price are configurable estimates [TBD - source needed], not sourced values.
"""

from dataclasses import dataclass
from datetime import date, timedelta

FAIR_LOW, FAIR_HIGH = 1.2, 1.5
FAIR_MID = (FAIR_LOW + FAIR_HIGH) / 2
FLAG_DEVIATION = 0.30
MIN_FARE = 50
DEFAULT_ENGINE_CC = 1000
# (engine size upper bound in cc, litres per 100 km)
CONSUMPTION = ((1000, 6.5), (1300, 7.5), (1800, 9.0), (10_000, 11.0))


def litres_per_100km(engine_cc: int | None) -> float:
    cc = engine_cc or DEFAULT_ENGINE_CC
    return next(l100 for limit, l100 in CONSUMPTION if cc <= limit)


def round10(pkr: float) -> int:
    return max(MIN_FARE, int(round(pkr / 10.0)) * 10)


@dataclass(frozen=True)
class Baseline:
    distance_m: float
    fuel_cost: int
    fair_low: int
    fair_high: int
    market_fair: int


def baseline(distance_m: float, engine_cc: int | None, fuel_price: float) -> Baseline:
    fuel = distance_m / 1000 * litres_per_100km(engine_cc) / 100 * fuel_price
    return Baseline(distance_m, round10(fuel), round10(fuel * FAIR_LOW), round10(fuel * FAIR_HIGH),
                    round10(fuel * FAIR_MID))


def deviation(amount: int, market_fair: int) -> float:
    return (amount - market_fair) / market_fair


def flagged(amount: int, market_fair: int) -> bool:
    return abs(deviation(amount, market_fair)) > FLAG_DEVIATION


def week_start(d: date) -> date:
    """Monday of the settlement week (PKT calendar date)."""
    return d - timedelta(days=d.weekday())
