"""Shared request dependencies: identity provider, clock, current user."""

from datetime import UTC, datetime

from fastapi import Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.adapters.ports import IIdentityProvider
from app.core.config import get_settings
from app.core.db import get_session
from app.core.envelope import AppError, ErrorCode
from app.db.models import User
from app.domain.auth.tokens import TokenExpired, TokenInvalid, decode_access_token


def get_identity_provider() -> IIdentityProvider:
    from app.adapters.firebase_identity import FirebaseIdentityProvider

    return FirebaseIdentityProvider()


def get_storage():
    """Private document storage (Task-2.2). Local disk until an S3/R2 account exists (project profile section 12)."""
    from app.adapters.local_storage import LocalDiskStorage

    s = get_settings()
    return LocalDiskStorage(s.storage_dir, s.jwt_secret.get_secret_value())


def get_now() -> datetime:
    """Current UTC instant. Overridden in tests to exercise the 22:00 lock."""
    return datetime.now(UTC)


def request_id(request: Request) -> str:
    return getattr(request.state, "request_id", "unknown")


async def current_user(request: Request, session: AsyncSession = Depends(get_session)) -> User:
    header = request.headers.get("authorization", "")
    scheme, _, token = header.partition(" ")
    if scheme.lower() != "bearer" or not token:
        raise AppError(ErrorCode.UNAUTHENTICATED, "Sign in required.")
    try:
        claims = decode_access_token(token, get_settings().jwt_secret.get_secret_value())
    except TokenExpired:
        raise AppError(ErrorCode.TOKEN_EXPIRED, "Session expired.") from None
    except TokenInvalid:
        raise AppError(ErrorCode.UNAUTHENTICATED, "Invalid session.") from None
    user = await session.get(User, claims.user_id)
    if user is None or not user.is_active:
        raise AppError(ErrorCode.UNAUTHENTICATED, "Account not available.")
    return user
