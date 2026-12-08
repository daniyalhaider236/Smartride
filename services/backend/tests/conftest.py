import uuid
from datetime import UTC, datetime

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

from app.adapters.ports import VerifiedIdentity
from app.api.deps import get_identity_provider, get_now
from app.core import db
from app.core.config import get_settings
from app.main import create_app

TEST_PREFIX = "pytest-"


class FakeIdentity:
    """Accepts tokens shaped 'ok:<uid>:<phone>'; anything else is rejected."""

    deleted: list[str] = []  # logins removed through delete_login

    async def verify_id_token(self, token: str) -> VerifiedIdentity:
        if not token.startswith("ok:"):
            raise ValueError("bad token")
        _, uid, phone = token.split(":", 2)
        return VerifiedIdentity(provider_uid=uid, phone_number=phone)

    async def delete_login(self, provider_uid: str) -> None:
        FakeIdentity.deleted.append(provider_uid)


@pytest.fixture
async def client():
    app = create_app()
    app.dependency_overrides[get_identity_provider] = FakeIdentity
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as c:
        yield c
    await db.get_engine().dispose()
    db.get_engine.cache_clear()
    db.get_sessionmaker.cache_clear()
    engine = create_async_engine(get_settings().database_url.get_secret_value())
    async with engine.begin() as conn:
        test_users = "SELECT id FROM users WHERE firebase_uid LIKE :p"
        # Test staff and their audit rows. The append-only trigger is lifted only inside this cleanup transaction,
        # and only rows written by test staff accounts are removed (Task-4.8).
        await conn.execute(text("ALTER TABLE sensitive_access_log DISABLE TRIGGER trg_sensitive_access_log_append_only"))
        await conn.execute(text("DELETE FROM sensitive_access_log WHERE actor_id IN "
                                "(SELECT id FROM staff_users WHERE email LIKE 'pytest-%')"))
        await conn.execute(text("ALTER TABLE sensitive_access_log ENABLE TRIGGER trg_sensitive_access_log_append_only"))
        await conn.execute(text("DELETE FROM staff_users WHERE email LIKE 'pytest-%'"))
        await conn.execute(text(f"DELETE FROM safety_events WHERE reporter_id IN ({test_users}) OR trip_id IN (SELECT id FROM trips WHERE driver_id IN ({test_users}))"), {"p": TEST_PREFIX + "%"})
        await conn.execute(text(f"DELETE FROM trip_members WHERE rider_id IN ({test_users}) OR trip_id IN (SELECT id FROM trips WHERE driver_id IN ({test_users}))"), {"p": TEST_PREFIX + "%"})
        await conn.execute(text("DELETE FROM daily_ride_instances WHERE rider_id IN (SELECT id FROM users WHERE firebase_uid LIKE :p)"), {"p": TEST_PREFIX + "%"})
        await conn.execute(text(f"DELETE FROM trips WHERE driver_id IN ({test_users})"), {"p": TEST_PREFIX + "%"})
        await conn.execute(text("DELETE FROM vehicles WHERE driver_id IN (SELECT id FROM users WHERE firebase_uid LIKE :p)"), {"p": TEST_PREFIX + "%"})
        await conn.execute(text("DELETE FROM users WHERE firebase_uid LIKE :p"), {"p": TEST_PREFIX + "%"})
    await engine.dispose()


@pytest.fixture
def firebase_token():
    def make(phone: str | None = None) -> str:
        phone = phone or f"+9230{uuid.uuid4().int % 10**8:08d}"
        return f"ok:{TEST_PREFIX}{uuid.uuid4().hex}:{phone}"
    return make


# Monday 2026-12-07, 10:00 PKT (05:00 UTC)
MON_MORNING = datetime(2026, 12, 7, 5, 0, tzinfo=UTC)


@pytest.fixture
def at(client):
    """Set the server clock: at(datetime)."""
    app = client._transport.app

    def set_now(when: datetime):
        app.dependency_overrides[get_now] = lambda: when
    set_now(MON_MORNING)
    return set_now


@pytest.fixture
async def rider(client, firebase_token):
    r = await client.post("/api/v1/auth/exchange-firebase-token", json={"firebase_id_token": firebase_token()})
    return {"Authorization": f"Bearer {r.json()['data']['access_token']}"}


@pytest.fixture(autouse=True)
def ga_in_process(monkeypatch):
    """Spawning the GA process costs 1-2 s per run; tests run it in-process. test_watchdog.py turns isolation on."""
    from app.services import optimiser_runner
    monkeypatch.setattr(optimiser_runner, "ISOLATE", False)


@pytest.fixture(autouse=True)
def relay_off(monkeypatch):
    """Never run the outbox relay over the shared development database during tests (it could push real users).
    tests/test_relay.py calls relay_once directly, restricted to its own test users."""
    from app.services import relay

    async def nothing():
        return {}
    monkeypatch.setattr(relay, "run_relay", nothing)
    from app.worker import jobs
    monkeypatch.setattr(jobs, "relay_outbox", nothing)
    monkeypatch.setattr(jobs, "reassign_tick", nothing)  # tests call reassignment.tick directly, scoped to their trips
    monkeypatch.setattr(jobs, "noshow_tick", nothing)  # tests call noshow.tick directly, scoped to their riders  # also skips SOS escalation over development data
