"""Adapter interfaces (project profile section 12). Domain code depends only on these.

Concrete adapters live beside this file and are the only place vendor SDKs are imported.
"""

from dataclasses import dataclass
from typing import Protocol


@dataclass(frozen=True)
class VerifiedIdentity:
    """Result of verifying an external sign-in token."""

    provider_uid: str
    phone_number: str | None


class IIdentityProvider(Protocol):
    """Verifies a client sign-in token (Firebase in production, a fake in tests)."""

    async def verify_id_token(self, token: str) -> VerifiedIdentity: ...

    async def delete_login(self, provider_uid: str) -> None:
        """Removes the provider-side login of a deleted account. Already gone is not an error."""
        ...


@dataclass(frozen=True)
class Coordinate:
    lat: float
    lng: float


class IGeocodingProvider(Protocol):
    async def reverse(self, point: Coordinate) -> str | None: ...


class IStorageProvider(Protocol):
    async def presign_upload(self, key: str, content_type: str, expires_s: int = 900) -> str: ...
    async def presign_download(self, key: str, expires_s: int = 900) -> str: ...


class INotificationProvider(Protocol):
    async def send_push(self, user_id: str, title: str, body: str, data: dict[str, str] | None = None) -> None: ...


class ISMSProvider(Protocol):
    async def send(self, to_number: str, message: str) -> None: ...
