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
    """Private object storage (Task-2.2, FR02-01). URLs are pre-signed and short-lived; nothing is public."""

    async def presign_upload(self, key: str, content_type: str, expires_s: int = 900) -> str: ...
    async def presign_download(self, key: str, expires_s: int = 900) -> str: ...

    async def size(self, key: str) -> int | None:
        """Bytes stored under `key`, or None if nothing was uploaded."""
        ...


class PushTokenInvalid(Exception):
    """The device token is no longer valid (app removed, token rotated); delete it, do not retry."""


class PushFailed(Exception):
    """Sending failed for now (network, quota, provider outage); retry later."""


class ISmsProvider(Protocol):
    """Sends one text message (Task-3.5, SOS to emergency contacts). Raises PushFailed to retry."""

    async def send_sms(self, phone_e164: str, text: str) -> None: ...


class INotificationProvider(Protocol):
    """Sends one high-priority push to one device token (Task-3.8; FR14-02). FCM in production, a fake in tests."""

    async def send(self, token: str, title: str, body: str, data: dict[str, str]) -> None: ...


class ISMSProvider(Protocol):
    async def send(self, to_number: str, message: str) -> None: ...
