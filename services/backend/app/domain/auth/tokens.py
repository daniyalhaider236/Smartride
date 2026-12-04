"""Access and refresh token rules (ADR-0001, Genesis Q5.11). Pure logic, no I/O."""

import hashlib
import secrets
import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta

import jwt

ALGORITHM = "HS256"
ISSUER = "smartride"


@dataclass(frozen=True)
class AccessClaims:
    user_id: uuid.UUID
    active_role: str


def new_access_token(user_id: uuid.UUID, active_role: str, secret: str, ttl_s: int, now: datetime | None = None) -> str:
    now = now or datetime.now(UTC)
    payload = {
        "sub": str(user_id),
        "role": active_role,
        "iss": ISSUER,
        "iat": int(now.timestamp()),
        "exp": int((now + timedelta(seconds=ttl_s)).timestamp()),
        "jti": uuid.uuid4().hex,
        "typ": "access",
    }
    return jwt.encode(payload, secret, algorithm=ALGORITHM)


class TokenExpired(Exception):
    pass


class TokenInvalid(Exception):
    pass


def decode_access_token(token: str, secret: str) -> AccessClaims:
    try:
        data = jwt.decode(token, secret, algorithms=[ALGORITHM], issuer=ISSUER, options={"require": ["exp", "sub"]})
    except jwt.ExpiredSignatureError as exc:
        raise TokenExpired from exc
    except jwt.PyJWTError as exc:
        raise TokenInvalid from exc
    if data.get("typ") != "access":
        raise TokenInvalid
    return AccessClaims(user_id=uuid.UUID(data["sub"]), active_role=data.get("role", "rider"))


def new_refresh_token() -> str:
    """Opaque random token; only its hash is stored."""
    return secrets.token_urlsafe(48)


def hash_refresh_token(token: str) -> str:
    return hashlib.sha256(token.encode()).hexdigest()
