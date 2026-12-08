"""Backup and surge ride offers for drivers (Task-5.8, FR08-02/03, UC08 steps 2-3)."""

import uuid
from datetime import datetime

from fastapi import APIRouter, Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import User
from app.services import reassignment as svc
from app.services import relay

router = APIRouter(prefix="/reassignment-offers", tags=["trips"])


@router.get("")
async def list_offers(request: Request, user: User = Depends(current_user),
                      session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    return success_body(await svc.open_offers(session, user, now), request_id(request))


@router.post("/{offer_id}/accept")
async def accept_offer(offer_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                       session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    out = await svc.accept(session, user, offer_id, now)
    await session.commit()
    relay.nudge_if_queued(session)  # riders hear about their new driver right away
    return success_body(out, request_id(request))


@router.post("/{offer_id}/decline")
async def decline_offer(offer_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                        session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    out = await svc.decline(session, user, offer_id, now)
    await session.commit()
    return success_body(out, request_id(request))
