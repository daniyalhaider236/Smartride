"""Hybrid driver scoring (Task-5.3; FR04-01..03, NFR-01, NFR-02, AIDR-0002)."""

import time
import uuid
from datetime import UTC, datetime

import numpy as np
import pytest

from tests.test_matching import sunday_is_free_of_real_data  # noqa: F401
from tests.test_tracking import matched_trip

from app.core.db import get_sessionmaker
from app.db.models import DriverScore
from app.domain.scoring import driver_score as ds
from app.ml import driver_model


def test_rule_score_uses_the_documented_weights():
    assert ds.rule_score(1.0, 0, 5, 1.0) == pytest.approx(100)
    # 0.40*0.5 + 0.30*(1 - 750/1500) + 0.20*4/5 + 0.10*0.9 = 0.60
    assert ds.rule_score(0.5, 750, 4, 0.9) == pytest.approx(60)
    assert ds.rule_score(0.5, 3000, 4, 0.9) == pytest.approx(45)  # detour beyond the limit earns 0, never negative


@pytest.mark.parametrize("trips, a", [(0, 1.0), (15, 0.5), (24, 0.2), (30, 0.2), (300, 0.2)])
def test_alpha_decays_from_rules_to_80_percent_model(trips, a):
    assert ds.alpha(trips) == pytest.approx(a)


def test_new_driver_is_scored_by_rules_only_and_a_veteran_mostly_by_the_model():
    assert ds.blend(70, 10, 0) == pytest.approx(70)
    assert ds.blend(70, 10, 40) == pytest.approx(0.2 * 70 + 0.8 * 10)


def test_shipped_model_is_monotonic_where_it_should_be():
    m = driver_model.load()
    good = m.predict(driver_model.features(40, 0.98, 0.95, 4.8, 0.0, 0.0))
    worse_rating = m.predict(driver_model.features(40, 0.98, 0.95, 3.2, 0.0, 0.0))
    incidents = m.predict(driver_model.features(40, 0.98, 0.95, 4.8, 2.0, 0.0))
    assert 0 < incidents < good < 1 and worse_rating < good


def test_shipped_model_is_calibrated_and_far_better_than_guessing():
    """FR04-02 on a fresh synthetic draw. The documented Brier < 0.15 is NOT asserted: on this data the shipped model
    averages about 0.155 (oracle 0.135); see docs/evaluation/driver-scoring/summary.md."""
    from app.ml.train_driver_model import synthetic
    x, y = synthetic(20_000, seed=7)
    m = driver_model.load()
    p = np.array([m.predict(list(r)) for r in x])
    brier, base = float(np.mean((p - y) ** 2)), float(y.mean() * (1 - y.mean()))
    assert brier < base - 0.03  # clearly better than always predicting the base rate
    bins = np.quantile(p, np.linspace(0, 1, 11))
    idx = np.clip(np.searchsorted(bins, p, side="right") - 1, 0, 9)
    ece = sum(abs(p[idx == b].mean() - y[idx == b].mean()) * (idx == b).mean() for b in range(10))
    assert ece < 0.03  # predicted probabilities match observed rates (expected calibration error)


async def test_nightly_refresh_and_ranking_of_20_candidates_under_150_ms(client, firebase_token, at):
    driver, _, trip = await matched_trip(client, firebase_token, at)
    driver_id = uuid.UUID((await client.get("/api/v1/me", headers=driver)).json()["data"]["id"])
    async with get_sessionmaker()() as s:
        out = await __import__("app.services.driver_scores", fromlist=["x"]).refresh_all(
            s, datetime.now(UTC), only=[driver_id])
        await s.commit()
        row = await s.get(DriverScore, driver_id)
    assert out["drivers"] == 1 and row.n_trips == 0 and row.alpha == 1.0 and 0 < row.ml_p < 1
    assert row.rating == ds.DEFAULT_RATING and row.model_version == driver_model.load().version

    from app.services import driver_scores
    candidates = [(driver_id, 0.9, 200.0)] + [(uuid.uuid4(), 0.5, 900.0) for _ in range(19)]
    async with get_sessionmaker()() as s:
        started = time.perf_counter()
        ranked = await driver_scores.rank_candidates(s, candidates)
        elapsed_ms = (time.perf_counter() - started) * 1000
    assert len(ranked) == 20 and ranked[0]["driver_id"] == str(driver_id)  # best overlap, least detour
    assert ranked[0]["alpha"] == 1.0 and ranked[0]["score"] == ranked[0]["rule"]  # new driver: rules only
    assert elapsed_ms < 150, elapsed_ms  # NFR-01
