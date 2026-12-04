"""Standard response envelopes and application errors (ADR-0001, project profile section 5)."""

from datetime import UTC, datetime
from enum import StrEnum
from typing import Any

from fastapi import status


class ErrorCode(StrEnum):
    VALIDATION_ERROR = "VALIDATION_ERROR"
    UNAUTHENTICATED = "UNAUTHENTICATED"
    TOKEN_EXPIRED = "TOKEN_EXPIRED"
    INVALID_FIREBASE_TOKEN = "INVALID_FIREBASE_TOKEN"
    FORBIDDEN = "FORBIDDEN"
    ROLE_REQUIRED = "ROLE_REQUIRED"
    DRIVER_PROFILE_REQUIRED = "DRIVER_PROFILE_REQUIRED"
    NOT_FOUND = "NOT_FOUND"
    CONFLICT = "CONFLICT"
    CONFIRMATION_LOCKED = "CONFIRMATION_LOCKED"
    INVALID_STATE_TRANSITION = "INVALID_STATE_TRANSITION"
    SEAT_CAPACITY_EXCEEDED = "SEAT_CAPACITY_EXCEEDED"
    OUTSIDE_SERVICE_AREA = "OUTSIDE_SERVICE_AREA"
    RATE_LIMITED = "RATE_LIMITED"
    INTERNAL_ERROR = "INTERNAL_ERROR"


DEFAULT_STATUS: dict[ErrorCode, int] = {
    ErrorCode.VALIDATION_ERROR: status.HTTP_422_UNPROCESSABLE_CONTENT,
    ErrorCode.UNAUTHENTICATED: status.HTTP_401_UNAUTHORIZED,
    ErrorCode.TOKEN_EXPIRED: status.HTTP_401_UNAUTHORIZED,
    ErrorCode.INVALID_FIREBASE_TOKEN: status.HTTP_401_UNAUTHORIZED,
    ErrorCode.FORBIDDEN: status.HTTP_403_FORBIDDEN,
    ErrorCode.ROLE_REQUIRED: status.HTTP_403_FORBIDDEN,
    ErrorCode.DRIVER_PROFILE_REQUIRED: status.HTTP_403_FORBIDDEN,
    ErrorCode.NOT_FOUND: status.HTTP_404_NOT_FOUND,
    ErrorCode.CONFLICT: status.HTTP_409_CONFLICT,
    ErrorCode.CONFIRMATION_LOCKED: status.HTTP_409_CONFLICT,
    ErrorCode.INVALID_STATE_TRANSITION: status.HTTP_409_CONFLICT,
    ErrorCode.SEAT_CAPACITY_EXCEEDED: status.HTTP_409_CONFLICT,
    ErrorCode.OUTSIDE_SERVICE_AREA: status.HTTP_422_UNPROCESSABLE_CONTENT,
    ErrorCode.RATE_LIMITED: status.HTTP_429_TOO_MANY_REQUESTS,
    ErrorCode.INTERNAL_ERROR: status.HTTP_500_INTERNAL_SERVER_ERROR,
}


class AppError(Exception):
    """Raise from any layer; converted to the error envelope by the API."""

    def __init__(
        self,
        code: ErrorCode,
        message: str,
        details: dict[str, Any] | None = None,
        http_status: int | None = None,
    ) -> None:
        super().__init__(message)
        self.code = code
        self.message = message
        self.details = details or {}
        self.http_status = http_status or DEFAULT_STATUS[code]


def _meta(request_id: str) -> dict[str, str]:
    return {
        "request_id": request_id,
        "timestamp": datetime.now(UTC).isoformat().replace("+00:00", "Z"),
    }


def success_body(data: Any, request_id: str) -> dict[str, Any]:
    return {"success": True, "data": data, "meta": _meta(request_id)}


def error_body(
    code: ErrorCode, message: str, request_id: str, details: dict[str, Any] | None = None
) -> dict[str, Any]:
    return {
        "success": False,
        "error": {"code": code.value, "message": message, "details": details or {}},
        "meta": _meta(request_id),
    }
