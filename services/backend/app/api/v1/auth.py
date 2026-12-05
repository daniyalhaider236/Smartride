"""Phone login via Firebase, token refresh and logout (ADR-0001 §2.3)."""

import logging

from fastapi import APIRouter, Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.adapters.ports import IIdentityProvider
from app.api.deps import current_user, get_identity_provider, request_id
from app.api.v1.me import user_out
from app.api.v1.schemas import FirebaseExchangeRequest, RefreshRequest, TokenPairOut
from app.core.config import get_settings
from app.core.db import get_session
from app.core.envelope import AppError, ErrorCode, success_body
from app.db.models import User
from app.services import accounts

logger = logging.getLogger("smartride.auth")
router = APIRouter(prefix="/auth", tags=["auth"])


async def _pair(session: AsyncSession, user: User, access: str, refresh: str) -> dict:
    out = TokenPairOut(access_token=access, refresh_token=refresh,
                       access_expires_in=get_settings().jwt_access_ttl_seconds,
                       user=await user_out(session, user))
    return out.model_dump(mode="json")


@router.post("/exchange-firebase-token")
async def exchange_firebase_token(body: FirebaseExchangeRequest, request: Request,
                                  session: AsyncSession = Depends(get_session),
                                  identity: IIdentityProvider = Depends(get_identity_provider)):
    try:
        verified = await identity.verify_id_token(body.firebase_id_token)
    except Exception as exc:  # adapter-specific errors all mean the token is not acceptable
        logger.warning("Firebase token rejected: %s: %s", type(exc).__name__, str(exc)[:200])
        raise AppError(ErrorCode.INVALID_FIREBASE_TOKEN, "Phone verification could not be confirmed.") from exc
    user = await accounts.upsert_user(session, verified)
    access, refresh = await accounts.issue_tokens(session, user, get_settings(), body.device_id)
    data = await _pair(session, user, access, refresh)
    await session.commit()
    return success_body(data, request_id(request))


@router.post("/refresh")
async def refresh_tokens(body: RefreshRequest, request: Request, session: AsyncSession = Depends(get_session)):
    user, access, refresh = await accounts.rotate_refresh(session, body.refresh_token, get_settings())
    data = await _pair(session, user, access, refresh)
    await session.commit()
    return success_body(data, request_id(request))


@router.post("/logout")
async def logout(body: RefreshRequest, request: Request, user: User = Depends(current_user),
                 session: AsyncSession = Depends(get_session)):
    await accounts.revoke_refresh(session, user, body.refresh_token)
    await session.commit()
    return success_body(None, request_id(request))
