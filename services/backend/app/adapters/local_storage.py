"""LocalDiskStorage: the development `IStorageProvider` (project profile section 12; Task-2.2).

Objects live under `settings.storage_dir`, outside the web root. A pre-signed URL is the relative path
`/api/v1/storage/{token}`, where the token is a JWT (`typ: storage`) naming the key, the operation, the content
type and a 15-minute expiry, signed with the server secret. Nothing is reachable without a fresh token, which is
the same guarantee S3/R2 pre-signed URLs give; an S3 adapter can replace this one without changing callers.
"""

import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from pathlib import Path

import jwt

from app.domain.auth.tokens import ALGORITHM, ISSUER

URL_PREFIX = "/api/v1/storage/"


class StorageTokenInvalid(Exception):
    pass


@dataclass(frozen=True)
class Grant:
    key: str
    op: str  # "put" | "get"
    content_type: str | None


def _safe(key: str) -> str:
    parts = key.split("/")
    if not key or key.startswith("/") or any(p in ("", ".", "..") or "\\" in p or ":" in p for p in parts):
        raise ValueError(f"bad storage key {key!r}")
    return key


class LocalDiskStorage:
    def __init__(self, root: str | Path, secret: str):
        self.root = Path(root)
        self._secret = secret

    def _path(self, key: str) -> Path:
        return self.root.joinpath(*_safe(key).split("/"))

    def _token(self, key: str, op: str, content_type: str | None, expires_s: int) -> str:
        now = datetime.now(UTC)
        return jwt.encode({"typ": "storage", "iss": ISSUER, "key": _safe(key), "op": op, "ct": content_type,
                           "jti": uuid.uuid4().hex, "exp": int((now + timedelta(seconds=expires_s)).timestamp())},
                          self._secret, algorithm=ALGORITHM)

    async def presign_upload(self, key: str, content_type: str, expires_s: int = 900) -> str:
        return URL_PREFIX + self._token(key, "put", content_type, expires_s)

    async def presign_download(self, key: str, expires_s: int = 900) -> str:
        return URL_PREFIX + self._token(key, "get", None, expires_s)

    async def size(self, key: str) -> int | None:
        p = self._path(key)
        return p.stat().st_size if p.is_file() else None

    def grant(self, token: str) -> Grant:
        try:
            d = jwt.decode(token, self._secret, algorithms=[ALGORITHM], issuer=ISSUER,
                           options={"require": ["exp", "key", "op"]})
        except jwt.PyJWTError as e:
            raise StorageTokenInvalid(str(e)) from e
        if d.get("typ") != "storage" or d["op"] not in ("put", "get"):
            raise StorageTokenInvalid("not a storage token")
        return Grant(_safe(d["key"]), d["op"], d.get("ct"))

    def write(self, key: str, data: bytes) -> None:
        p = self._path(key)
        p.parent.mkdir(parents=True, exist_ok=True)
        tmp = p.with_suffix(p.suffix + ".part")
        tmp.write_bytes(data)
        tmp.replace(p)

    def read(self, key: str) -> bytes | None:
        p = self._path(key)
        return p.read_bytes() if p.is_file() else None

    def delete(self, key: str) -> None:
        self._path(key).unlink(missing_ok=True)
