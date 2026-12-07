"""FastAPI application factory: request IDs, envelopes and error handling (ADR-0001)."""

import logging
import uuid
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.api import tracking_page
from app.api.v1.router import api_router
from app.core.config import get_settings
from app.core.db import database_ok, get_engine
from app.core.envelope import AppError, ErrorCode, error_body, success_body

logger = logging.getLogger("smartride")

REQUEST_ID_HEADERS = ("x-request-id", "x-correlation-id")

_HTTP_CODE_MAP = {
    401: ErrorCode.UNAUTHENTICATED,
    403: ErrorCode.FORBIDDEN,
    404: ErrorCode.NOT_FOUND,
    405: ErrorCode.NOT_FOUND,
    409: ErrorCode.CONFLICT,
    429: ErrorCode.RATE_LIMITED,
}


def _request_id(request: Request) -> str:
    return getattr(request.state, "request_id", "unknown")


@asynccontextmanager
async def lifespan(_: FastAPI):
    yield
    await get_engine().dispose()


def create_app() -> FastAPI:
    settings = get_settings()
    app = FastAPI(
        title="SmartRide API",
        version=settings.app_version,
        lifespan=lifespan,
        docs_url="/docs" if settings.is_development else None,
        redoc_url=None,
    )

    @app.middleware("http")
    async def request_id_middleware(request: Request, call_next):
        incoming = next((request.headers[h] for h in REQUEST_ID_HEADERS if h in request.headers), None)
        rid = (incoming or f"req_{uuid.uuid4().hex}")[:64]
        request.state.request_id = rid
        response = await call_next(request)
        response.headers["X-Request-ID"] = rid
        return response

    @app.exception_handler(AppError)
    async def app_error_handler(request: Request, exc: AppError):
        return JSONResponse(
            status_code=exc.http_status,
            content=error_body(exc.code, exc.message, _request_id(request), exc.details),
        )

    @app.exception_handler(RequestValidationError)
    async def validation_handler(request: Request, exc: RequestValidationError):
        fields = [
            {"field": ".".join(str(p) for p in e.get("loc", ())), "message": e.get("msg", "")}
            for e in exc.errors()
        ]
        return JSONResponse(
            status_code=422,
            content=error_body(
                ErrorCode.VALIDATION_ERROR, "Request validation failed.", _request_id(request), {"fields": fields}
            ),
        )

    @app.exception_handler(StarletteHTTPException)
    async def http_error_handler(request: Request, exc: StarletteHTTPException):
        code = _HTTP_CODE_MAP.get(exc.status_code, ErrorCode.INTERNAL_ERROR)
        message = exc.detail if isinstance(exc.detail, str) else "Request failed."
        return JSONResponse(status_code=exc.status_code, content=error_body(code, message, _request_id(request)))

    @app.exception_handler(Exception)
    async def unhandled_handler(request: Request, exc: Exception):
        logger.exception("Unhandled error", extra={"request_id": _request_id(request)})
        return JSONResponse(
            status_code=500,
            content=error_body(ErrorCode.INTERNAL_ERROR, "Something went wrong.", _request_id(request)),
        )

    @app.get("/health", tags=["system"])
    async def health(request: Request):
        db = await database_ok()
        data = {"status": "ok" if db else "degraded", "database": "ok" if db else "unavailable",
                "version": settings.app_version}
        return success_body(data, _request_id(request))

    app.include_router(api_router, prefix="/api/v1")
    app.include_router(tracking_page.router)  # public SOS live-tracking page /t/{alert_id} (Task-3.5)
    return app


app = create_app()
