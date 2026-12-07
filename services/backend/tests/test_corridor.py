"""Corridor anomaly engine (Task-5.4; TC-11 steps 1-3 and 5, FR11-01/02). Pure: no database."""

import math
from datetime import UTC, datetime, timedelta

from app.domain.safety import corridor as cor
from app.domain.safety import scenarios

T0 = datetime(2026, 12, 14, 2, 30, tzinfo=UTC)
C = cor.Corridor(scenarios.ROUTE)


def at_offset(along_m, off_m):
    a, b = C.route
    L = math.dist(a, b)
    ux, uy = (b[0] - a[0]) / L, (b[1] - a[1]) / L
    return scenarios._latlng(C, a[0] + ux * along_m - uy * off_m, a[1] + uy * along_m + ux * off_m)


def fixes(offsets, every_s=3.0, start=0.0, speed=10.0, along_speed=10.0):
    out = []
    for i, off in enumerate(offsets):
        lat, lng = at_offset(1000 + along_speed * every_s * i, off)
        out.append(cor.Fix(lat, lng, T0 + timedelta(seconds=start + every_s * i), speed))
    return out


def test_distance_is_metric_and_corridor_is_300_m():
    lat, lng = at_offset(5000, 299)
    assert abs(C.distance_m(lat, lng) - 299) < 1 and C.inside(lat, lng)
    lat, lng = at_offset(5000, 301)
    assert not C.inside(lat, lng)


def test_tc11_step1_jitter_inside_the_corridor_raises_nothing():
    jitter = [15 * math.sin(i * 1.7) for i in range(200)]
    assert cor.evaluate(C, fixes(jitter)) == []


def test_tc11_step2_deviation_at_60_seconds_once():
    path = [0] * 10 + [600] * 40 + [0] * 10  # 120 s outside
    found = cor.evaluate(C, fixes(path))
    assert [a.type for a in found] == [cor.DEVIATION]
    a = found[0]
    assert (a.detected_at - a.episode_start).total_seconds() == 60.0  # 21st fix outside at 3 s cadence
    assert a.evidence["max_distance_m"] > 590


def test_59_seconds_outside_is_not_a_deviation():
    assert cor.evaluate(C, fixes([0] * 5 + [600] * 20 + [0] * 5)) == []  # 20 fixes span 57 s


def test_tc11_step3_unscheduled_stop_after_300_seconds_outside_zones():
    stopped = [cor.Fix(*at_offset(4000, 20), T0 + timedelta(seconds=3 * i), 0.2) for i in range(120)]
    found = cor.evaluate(C, stopped)
    assert [a.type for a in found] == [cor.STOP]
    assert (found[0].detected_at - found[0].episode_start).total_seconds() >= 300


def test_stop_inside_a_pickup_zone_is_expected():
    zone = at_offset(4000, 0)
    c = cor.Corridor(scenarios.ROUTE, [zone])
    stopped = [cor.Fix(*at_offset(4000, 30), T0 + timedelta(seconds=3 * i), 0.0) for i in range(150)]
    assert cor.evaluate(c, stopped) == []


def test_derived_speed_ignores_parked_jitter():
    parked = [cor.Fix(*at_offset(4000, 12 * math.sin(i)), T0 + timedelta(seconds=3 * i), None) for i in range(130)]
    assert [a.type for a in cor.evaluate(C, parked)] == [cor.STOP]


def test_episode_identity_is_stable_when_more_fixes_arrive():
    path = fixes([600] * 30)
    first = cor.evaluate(C, path[:25])[0].episode_start
    assert cor.evaluate(C, path)[0].episode_start == first


def test_tc11_step5_simulated_suite_meets_95_percent():
    rows = scenarios.run(per_kind=10)
    assert 100 * sum(r["correct"] for r in rows) / len(rows) >= 95
    for t in (cor.DEVIATION, cor.STOP):
        assert scenarios.confusion(rows, t)["fp"] == 0  # no false alarms on normal driving
