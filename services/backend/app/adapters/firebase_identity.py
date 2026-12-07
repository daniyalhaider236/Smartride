"""Firebase implementation of IIdentityProvider. The only module importing firebase_admin."""

import asyncio
from functools import lru_cache

import firebase_admin
from firebase_admin import auth, credentials

from app.adapters.ports import VerifiedIdentity
from app.core.config import get_settings


class IdentityTokenInvalid(Exception):
    pass


@lru_cache
def _app() -> firebase_admin.App:
    path = get_settings().firebase_service_account_json
    if not path:
        raise RuntimeError("FIREBASE_SERVICE_ACCOUNT_JSON is not configured")
    return firebase_admin.initialize_app(credentials.Certificate(path), name="smartride")


class FirebaseIdentityProvider:
    async def verify_id_token(self, token: str) -> VerifiedIdentity:
        def _verify() -> dict:
            return auth.verify_id_token(token, app=_app(), check_revoked=False, clock_skew_seconds=60)

        try:
            claims = await asyncio.to_thread(_verify)
        except (ValueError, auth.InvalidIdTokenError, auth.ExpiredIdTokenError, auth.CertificateFetchError) as exc:
            raise IdentityTokenInvalid(str(exc)) from exc
        if claims.get("firebase", {}).get("sign_in_provider") != "phone" or not claims.get("phone_number"):
            raise IdentityTokenInvalid("Only phone sign-in is accepted")
        return VerifiedIdentity(provider_uid=claims["uid"], phone_number=claims["phone_number"])

    async def delete_login(self, provider_uid: str) -> None:
        def _delete() -> None:
            try:
                auth.delete_user(provider_uid, app=_app())
            except auth.UserNotFoundError:
                pass

        await asyncio.to_thread(_delete)
