"""Dispatcher console API (Task-4.8; FR13, UC13, TC-13). Staff sign in with an HTTP-only, SameSite=Strict cookie
carrying a staff JWT (role claim); rider/driver bearer tokens are not accepted here."""

import uuid
from datetime import datetime
from typing import Literal

from fastapi import APIRouter, Depends, Query, Request, Response
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_now, get_storage, request_id
from app.core.config import get_settings
from app.core.db import get_session
from app.core.envelope import AppError, ErrorCode, success_body
from app.db.models import StaffUser
from app.domain.auth import staff as staff_auth
from app.domain.auth.tokens import TokenExpired, TokenInvalid
from app.services import admin, fares, relay, verification

router = APIRouter(prefix="/admin", tags=["admin"])
COOKIE = "sr_staff"


class LoginRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    email: str = Field(min_length=3, max_length=120)
    password: str = Field(min_length=1, max_length=200)


class TransitionRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    to: Literal["ACKNOWLEDGED", "INVESTIGATING", "RESOLVED"]
    note: str | None = Field(default=None, max_length=500)


class RevealRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    reason: str = Field(min_length=3, max_length=255)


def _secret() -> str:
    return get_settings().jwt_secret.get_secret_value()


async def current_staff(request: Request, session: AsyncSession = Depends(get_session)) -> StaffUser:
    token = request.cookies.get(COOKIE)
    if not token:
        raise AppError(ErrorCode.UNAUTHENTICATED, "Sign in to the dispatcher console.")
    try:
        claims = staff_auth.decode_staff_token(token, _secret())
    except TokenExpired:
        raise AppError(ErrorCode.TOKEN_EXPIRED, "Your console session ended. Sign in again.") from None
    except TokenInvalid:
        raise AppError(ErrorCode.UNAUTHENTICATED, "Sign in to the dispatcher console.") from None
    s = await session.get(StaffUser, claims.staff_id)
    if s is None or not s.is_active:
        raise AppError(ErrorCode.UNAUTHENTICATED, "Account not available.")
    return s


@router.post("/auth/login")
async def login(body: LoginRequest, request: Request, response: Response, session: AsyncSession = Depends(get_session),
                now: datetime = Depends(get_now)):
    s = await admin.login(session, body.email, body.password, now)
    # Tokens use the wall clock (as the decoder does); `now` only drives the lockout rule.
    response.set_cookie(COOKIE, staff_auth.new_staff_token(s.id, s.role, _secret()),
                        max_age=staff_auth.SESSION_TTL_S, httponly=True, samesite="strict",
                        secure=get_settings().app_env == "production", path="/api/v1/admin")
    return success_body(admin.staff_view(s), request_id(request))


@router.post("/auth/logout")
async def logout(request: Request, response: Response):
    response.delete_cookie(COOKIE, path="/api/v1/admin", httponly=True, samesite="strict")
    return success_body(None, request_id(request))


@router.get("/me")
async def me(request: Request, staff: StaffUser = Depends(current_staff)):
    return success_body(admin.staff_view(staff), request_id(request))


@router.get("/alerts")
async def alerts(request: Request, status: Literal["NEW", "ACKNOWLEDGED", "INVESTIGATING", "RESOLVED"] | None = Query(None),
                 _: StaffUser = Depends(current_staff), session: AsyncSession = Depends(get_session),
                 now: datetime = Depends(get_now)):
    return success_body(await admin.list_alerts(session, status, now), request_id(request))


@router.get("/alerts/{alert_id}")
async def one_alert(alert_id: uuid.UUID, request: Request, _: StaffUser = Depends(current_staff),
                    session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    return success_body(await admin.alert(session, alert_id, now), request_id(request))


@router.post("/alerts/{alert_id}/transition")
async def transition(alert_id: uuid.UUID, body: TransitionRequest, request: Request,
                     staff: StaffUser = Depends(current_staff), session: AsyncSession = Depends(get_session),
                     now: datetime = Depends(get_now)):
    data = await admin.transition(session, staff, alert_id, body.to, body.note, now)
    relay.nudge_if_queued(session)  # the commuter's "alert reviewed" notice goes out after the commit
    return success_body(data, request_id(request))


@router.post("/alerts/{alert_id}/reveal-phone")
async def reveal_phone(alert_id: uuid.UUID, body: RevealRequest, request: Request,
                       staff: StaffUser = Depends(current_staff), session: AsyncSession = Depends(get_session)):
    return success_body(await admin.reveal_phone(session, staff, alert_id, body.reason), request_id(request))


@router.get("/fleet")
async def fleet(request: Request, _: StaffUser = Depends(current_staff), session: AsyncSession = Depends(get_session)):
    return success_body(await admin.fleet(session), request_id(request))


# ------------------------------------------------------------ driver verification (Task-2.2, FR02-02/03, UC02)

class DecisionRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    rejection_code: str | None = Field(default=None, max_length=30)


@router.get("/verifications")
async def verifications(request: Request, status: Literal["pending", "approved", "rejected"] = Query("pending"),
                        _: StaffUser = Depends(current_staff), session: AsyncSession = Depends(get_session)):
    return success_body(await verification.queue(session, status), request_id(request))


@router.get("/verifications/{driver_id}")
async def verification_case(driver_id: uuid.UUID, request: Request, _: StaffUser = Depends(current_staff),
                            session: AsyncSession = Depends(get_session)):
    return success_body(await verification.case(session, driver_id), request_id(request))


@router.post("/verifications/{driver_id}/documents/{document_id}/reveal")
async def reveal_document(driver_id: uuid.UUID, document_id: uuid.UUID, body: RevealRequest, request: Request,
                          staff: StaffUser = Depends(current_staff), session: AsyncSession = Depends(get_session),
                          storage=Depends(get_storage)):
    return success_body(await verification.reveal_document(session, storage, staff, driver_id, document_id,
                                                           body.reason), request_id(request))


@router.post("/verifications/{driver_id}/reveal-cnic")
async def reveal_cnic(driver_id: uuid.UUID, body: RevealRequest, request: Request,
                      staff: StaffUser = Depends(current_staff), session: AsyncSession = Depends(get_session)):
    return success_body(await verification.reveal_cnic(session, staff, driver_id, body.reason), request_id(request))


@router.post("/verifications/{driver_id}/{decision}")
async def decide(driver_id: uuid.UUID, decision: Literal["approve", "reject"], body: DecisionRequest,
                 request: Request, staff: StaffUser = Depends(current_staff),
                 session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    data = await verification.decide(session, staff, driver_id, decision == "approve", body.rejection_code, now)
    await session.commit()
    relay.nudge_if_queued(session)  # the driver hears the outcome right away (UC02 step 6)
    return success_body(data, request_id(request))


@router.get("/fares")
async def fare_audit(request: Request, flagged: bool = Query(True), _: StaffUser = Depends(current_staff),
                     session: AsyncSession = Depends(get_session)):
    """Live fare audit view (FR09-02, genesis Q1.11): offers, counters and deviation from the Market-Fair baseline."""
    return success_body(await fares.audit(session, flagged), request_id(request))
