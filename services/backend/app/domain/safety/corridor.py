"""Deterministic corridor anomaly engine (Task-5.4; documentation FR11-01/02, AIDR-0003 §2.1). Pure: no I/O.

A fix is inside the safety corridor when it lies within 300 m of the planned route polyline. Distances are computed in
metres in a local equirectangular projection centred on the route (error well under a metre across a city), so the
corridor equals a 300 m buffer in a metric projection; nothing is ever buffered in degrees (ADR-0002 §2.2).

Rules:
- DEVIATION_ANOMALY: outside the corridor continuously for >= 60 s (an inside fix ends the episode).
- UNSCHEDULED_STOP: slower than 3 km/h continuously for >= 300 s, every fix of it outside the scheduled zones
  (200 m around the trip's start, end, pickups and drop-offs).
"""

import math
from dataclasses import dataclass
from datetime import datetime

CORRIDOR_M = 300.0
DEVIATION_S = 60.0
STOP_SPEED_MPS = 3.0 / 3.6
STOP_S = 300.0
ZONE_M = 200.0
WINDOW_S = 420.0  # how much recent history a check needs: the longest rule (300 s) plus margin

DEVIATION = "DEVIATION_ANOMALY"
STOP = "UNSCHEDULED_STOP"

_M_PER_DEG_LAT = 110_574.0


@dataclass(frozen=True)
class Fix:
    lat: float
    lng: float
    event_time: datetime
    speed_mps: float | None = None


@dataclass(frozen=True)
class Anomaly:
    type: str
    episode_start: datetime  # first fix of the episode: the incident's identity, so each episode alerts once
    detected_at: datetime  # fix at which the rule was met
    lat: float
    lng: float
    evidence: dict


class Corridor:
    """The planned route (lat, lng) vertices and scheduled zones, in a local metric frame."""

    def __init__(self, route: list[tuple[float, float]], zones: list[tuple[float, float]] = (),
                 width_m: float = CORRIDOR_M):
        if len(route) < 2:
            raise ValueError("a route needs at least two points")
        self.lat0 = sum(p[0] for p in route) / len(route)
        self.lng0 = sum(p[1] for p in route) / len(route)
        self._k = 111_320.0 * math.cos(math.radians(self.lat0))  # metres per degree of longitude here
        self.route = [self.xy(*p) for p in route]
        self.zones = [self.xy(*z) for z in zones]
        self.width_m = width_m

    def xy(self, lat: float, lng: float) -> tuple[float, float]:
        return ((lng - self.lng0) * self._k, (lat - self.lat0) * _M_PER_DEG_LAT)

    def distance_m(self, lat: float, lng: float) -> float:
        """Shortest distance in metres from the point to the route polyline."""
        p = self.xy(lat, lng)
        best = math.inf
        for a, b in zip(self.route, self.route[1:], strict=False):
            dx, dy = b[0] - a[0], b[1] - a[1]
            seg2 = dx * dx + dy * dy
            t = 0.0 if seg2 == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / seg2))
            best = min(best, math.dist(p, (a[0] + t * dx, a[1] + t * dy)))
        return best

    def inside(self, lat: float, lng: float) -> bool:
        return self.distance_m(lat, lng) <= self.width_m

    def in_zone(self, lat: float, lng: float) -> bool:
        p = self.xy(lat, lng)
        return any(math.dist(p, z) <= ZONE_M for z in self.zones)


SPEED_BASELINE_S = 30.0  # derived speed is measured over this span so GPS jitter cannot fake motion


def _speeds(c: Corridor, fixes: list[Fix]) -> list[float]:
    """Device speed when given. Otherwise displacement over the last ~30 s (from the earliest fix at most 30 s back;
    for the first fixes, forward to the fix ~30 s later): +/-15 m jitter over 30 s reads as at most 1 m/s."""
    out = []
    times = [f.event_time for f in fixes]
    for i, f in enumerate(fixes):
        if f.speed_mps is not None:
            out.append(f.speed_mps)
            continue
        j = i
        while j > 0 and (f.event_time - times[j - 1]).total_seconds() <= SPEED_BASELINE_S:
            j -= 1
        k = i
        if j == i:  # nothing behind: look ahead instead
            while k + 1 < len(fixes) and (times[k + 1] - f.event_time).total_seconds() <= SPEED_BASELINE_S:
                k += 1
        a, b = (fixes[j], f) if j < i else (f, fixes[k])
        dt = (b.event_time - a.event_time).total_seconds()
        out.append(math.dist(c.xy(a.lat, a.lng), c.xy(b.lat, b.lng)) / dt if dt > 0 else math.inf)
    return out


def evaluate(c: Corridor, fixes: list[Fix]) -> list[Anomaly]:
    """Every anomaly episode in `fixes` (any order; sorted by device time here). Deterministic."""
    fixes = sorted(fixes, key=lambda f: f.event_time)
    found: list[Anomaly] = []
    speeds = _speeds(c, fixes)

    out_start: int | None = None
    out_raised = False
    stop_start: int | None = None
    stop_raised = False
    for i, f in enumerate(fixes):
        d = c.distance_m(f.lat, f.lng)
        # Deviation episode: consecutive fixes outside the corridor.
        if d > c.width_m:
            if out_start is None:
                out_start, out_raised = i, False
            span = (f.event_time - fixes[out_start].event_time).total_seconds()
            if not out_raised and span >= DEVIATION_S and i > out_start:
                out_raised = True
                worst = max(c.distance_m(x.lat, x.lng) for x in fixes[out_start:i + 1])
                found.append(Anomaly(DEVIATION, fixes[out_start].event_time, f.event_time, f.lat, f.lng, {
                    "rule": f"outside the {c.width_m:g} m corridor for {DEVIATION_S:g} s",
                    "seconds_outside": round(span, 1), "fixes": i - out_start + 1,
                    "max_distance_m": round(worst, 1), "corridor_m": c.width_m}))
        else:
            out_start = None
        # Stop episode: consecutive slow fixes, none of them inside a scheduled zone.
        if speeds[i] < STOP_SPEED_MPS and not c.in_zone(f.lat, f.lng):
            if stop_start is None:
                stop_start, stop_raised = i, False
            span = (f.event_time - fixes[stop_start].event_time).total_seconds()
            if not stop_raised and span >= STOP_S:
                stop_raised = True
                found.append(Anomaly(STOP, fixes[stop_start].event_time, f.event_time, f.lat, f.lng, {
                    "rule": f"below 3 km/h for {STOP_S:g} s outside pickup and drop-off zones",
                    "seconds_stopped": round(span, 1), "fixes": i - stop_start + 1,
                    "distance_from_route_m": round(d, 1)}))
        else:
            stop_start = None
    return found


def starts_mid_episode(c: Corridor, fixes: list[Fix]) -> bool:
    """True when the earliest fix could belong to an episode that began earlier (outside the corridor, or slow outside
    a zone). The caller then loads older fixes so the episode keeps its true start and is reported once."""
    if not fixes:
        return False
    fixes = sorted(fixes, key=lambda f: f.event_time)
    first = fixes[0]
    slow = _speeds(c, fixes[:2])[0] < STOP_SPEED_MPS
    return not c.inside(first.lat, first.lng) or (slow and not c.in_zone(first.lat, first.lng))
