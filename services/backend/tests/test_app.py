from fastapi import APIRouter

from app.core.envelope import AppError, ErrorCode


async def test_health_reports_database(client):
    r = await client.get("/health", headers={"X-Request-ID": "req_test1"})
    assert r.status_code == 200
    body = r.json()
    assert body["success"] is True
    assert body["data"]["database"] == "ok"
    assert body["meta"]["request_id"] == "req_test1"
    assert r.headers["X-Request-ID"] == "req_test1"


async def test_unknown_route_uses_error_envelope(client):
    r = await client.get("/api/v1/does-not-exist")
    assert r.status_code == 404
    body = r.json()
    assert body["success"] is False
    assert body["error"]["code"] == "NOT_FOUND"
    assert body["meta"]["request_id"].startswith("req_")


async def test_app_error_and_validation_envelopes():
    from httpx import ASGITransport, AsyncClient
    from pydantic import BaseModel

    from app.main import create_app

    app = create_app()
    router = APIRouter()

    class Body(BaseModel):
        seats: int

    @router.get("/boom")
    async def boom():
        raise AppError(ErrorCode.SEAT_CAPACITY_EXCEEDED, "Full.")

    @router.post("/validate")
    async def validate(body: Body):
        return {}

    app.include_router(router, prefix="/_test")  # /t/... is the public SOS tracking page
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as c:
        r = await c.get("/_test/boom")
        assert r.status_code == 409 and r.json()["error"]["code"] == "SEAT_CAPACITY_EXCEEDED"
        r = await c.post("/_test/validate", json={"seats": "many"})
        assert r.status_code == 422
        assert r.json()["error"]["code"] == "VALIDATION_ERROR"
        assert r.json()["error"]["details"]["fields"][0]["field"].endswith("seats")
