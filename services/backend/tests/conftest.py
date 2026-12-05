import uuid

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

from app.adapters.ports import VerifiedIdentity
from app.api.deps import get_identity_provider
from app.core import db
from app.core.config import get_settings
from app.main import create_app

TEST_PREFIX = "pytest-"


class FakeIdentity:
    """Accepts tokens shaped 'ok:<uid>:<phone>'; anything else is rejected."""

    async def verify_id_token(self, token: str) -> VerifiedIdentity:
        if not token.startswith("ok:"):
            raise ValueError("bad token")
        _, uid, phone = token.split(":", 2)
        return VerifiedIdentity(provider_uid=uid, phone_number=phone)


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
        await conn.execute(text("DELETE FROM daily_ride_instances WHERE rider_id IN (SELECT id FROM users WHERE firebase_uid LIKE :p)"), {"p": TEST_PREFIX + "%"})
        await conn.execute(text("DELETE FROM vehicles WHERE driver_id IN (SELECT id FROM users WHERE firebase_uid LIKE :p)"), {"p": TEST_PREFIX + "%"})
        await conn.execute(text("DELETE FROM users WHERE firebase_uid LIKE :p"), {"p": TEST_PREFIX + "%"})
    await engine.dispose()


@pytest.fixture
def firebase_token():
    def make(phone: str | None = None) -> str:
        phone = phone or f"+9230{uuid.uuid4().int % 10**8:08d}"
        return f"ok:{TEST_PREFIX}{uuid.uuid4().hex}:{phone}"
    return make
