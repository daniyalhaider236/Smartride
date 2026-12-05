"""Prototype proximity matcher, engine `proximity_v0` (Task-3.10, ADR-0006). Pure: no I/O.

Candidate pairs (rider ride, driver) come from PostGIS: both rider ends within MATCH_RADIUS_M of the
driver's route (measured on geography), pickup before drop-off along the route, and the pickup time inside
the driver's window. This module only decides who rides with whom, given remaining seats.

Greedy rule: riders with the fewest options go first (they are hardest to place), then the earliest pickup;
each takes the driver with the smallest detour that still has a seat.
"""

import uuid
from collections import defaultdict
from dataclasses import dataclass
from datetime import time

ENGINE = "proximity_v0"
MATCH_RADIUS_M = 2000.0
WINDOW_SLACK_MIN = 15


@dataclass(frozen=True)
class Candidate:
    ride_id: uuid.UUID
    driver_id: uuid.UUID
    pickup_time: time
    detour_m: float


def assign(candidates: list[Candidate], seats_left: dict[uuid.UUID, int]) -> dict[uuid.UUID, uuid.UUID]:
    """Return ride_id -> driver_id. Never gives a driver more riders than seats_left allows."""
    by_ride: dict[uuid.UUID, list[Candidate]] = defaultdict(list)
    for c in candidates:
        by_ride[c.ride_id].append(c)
    seats = dict(seats_left)
    order = sorted(by_ride, key=lambda r: (len(by_ride[r]), by_ride[r][0].pickup_time, str(r)))
    out: dict[uuid.UUID, uuid.UUID] = {}
    for ride in order:
        for c in sorted(by_ride[ride], key=lambda c: (c.detour_m, str(c.driver_id))):
            if seats.get(c.driver_id, 0) > 0:
                seats[c.driver_id] -= 1
                out[ride] = c.driver_id
                break
    return out
