"""Staff (dispatcher console) passwords and session tokens (Task-4.8; FR13-02). Pure logic, no I/O.

Passwords: scrypt from the standard library (no extra package), random 16-byte salt, constant-time comparison.
Tokens: JWT with `typ: staff` and the role claim; app tokens (`typ: access`) are never accepted here and staff tokens
are never accepted by the rider/driver API, because each decoder checks `typ`.
"""

import base64
import hashlib
import hmac
import secrets
import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta

import jwt

from app.domain.auth.tokens import ALGORITHM, ISSUER, TokenExpired, TokenInvalid

ROLES = ("super_admin", "dispatcher", "safety_officer")
SESSION_TTL_S = 8 * 3600  # one dispatcher shift
_N, _R, _P = 2**14, 8, 1
MIN_PASSWORD = 10


def hash_password(password: str) -> str:
    salt = secrets.token_bytes(16)
    digest = hashlib.scrypt(password.encode(), salt=salt, n=_N, r=_R, p=_P, dklen=32)
    return f"scrypt${_N}${_R}${_P}${base64.b64encode(salt).decode()}${base64.b64encode(digest).decode()}"


def verify_password(password: str, stored: str) -> bool:
    try:
        scheme, n, r, p, salt, digest = stored.split("$")
        if scheme != "scrypt":
            return False
        got = hashlib.scrypt(password.encode(), salt=base64.b64decode(salt), n=int(n), r=int(r), p=int(p),
                             dklen=len(base64.b64decode(digest)))
        return hmac.compare_digest(got, base64.b64decode(digest))
    except (ValueError, TypeError):
        return False


@dataclass(frozen=True)
class StaffClaims:
    staff_id: uuid.UUID
    role: str


def new_staff_token(staff_id: uuid.UUID, role: str, secret: str, now: datetime | None = None,
                    ttl_s: int = SESSION_TTL_S) -> str:
    now = now or datetime.now(UTC)
    return jwt.encode({"sub": str(staff_id), "role": role, "iss": ISSUER, "typ": "staff", "jti": uuid.uuid4().hex,
                       "iat": int(now.timestamp()), "exp": int((now + timedelta(seconds=ttl_s)).timestamp())},
                      secret, algorithm=ALGORITHM)


def decode_staff_token(token: str, secret: str) -> StaffClaims:
    try:
        data = jwt.decode(token, secret, algorithms=[ALGORITHM], issuer=ISSUER, options={"require": ["exp", "sub"]})
    except jwt.ExpiredSignatureError as exc:
        raise TokenExpired from exc
    except jwt.PyJWTError as exc:
        raise TokenInvalid from exc
    if data.get("typ") != "staff" or data.get("role") not in ROLES:
        raise TokenInvalid
    return StaffClaims(uuid.UUID(data["sub"]), data["role"])
