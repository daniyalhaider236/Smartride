"""Current user profile, active role and driver profile."""

import logging
from datetime import datetime
from typing import Literal

from fastapi import APIRouter, Depends, Request
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy.ext.asyncio import AsyncSession

from app.adapters.ports import IIdentityProvider
from app.api.deps import current_user, get_identity_provider, get_now, get_storage, request_id
from app.api.v1.schemas import (DriverProfileInput, DriverProfileOut, EmergencyContactsInput, PushTokenRequest,
                                UpdateMeRequest, UserOut, VehicleIO)
from app.core.db import get_session
from app.core.envelope import AppError, ErrorCode, success_body
from app.db.models import DriverProfile, User
from app.services import accounts, contacts, verification

router = APIRouter(prefix="/me", tags=["profile"])
log = logging.getLogger(__name__)


async def user_out(session: AsyncSession, user: User) -> UserOut:
    return UserOut(id=user.id, display_name=user.display_name, phone_verified=bool(user.phone_e164),
                   roles=user.roles, active_role=user.active_role, is_new=not user.display_name,
                   has_driver_profile=await accounts.has_driver_profile(session, user.id))


@router.get("")
async def get_me(request: Request, user: User = Depends(current_user), session: AsyncSession = Depends(get_session)):
    return success_body((await user_out(session, user)).model_dump(mode="json"), request_id(request))


@router.patch("")
async def update_me(body: UpdateMeRequest, request: Request, user: User = Depends(current_user),
                    session: AsyncSession = Depends(get_session)):
    if body.display_name is not None:
        user.display_name = body.display_name.strip()
    if body.active_role is not None:
        if body.active_role == "driver" and not await accounts.has_driver_profile(session, user.id):
            raise AppError(ErrorCode.DRIVER_PROFILE_REQUIRED, "Add your vehicle before switching to driver mode.")
        user.active_role = body.active_role
    await session.flush()
    data = (await user_out(session, user)).model_dump(mode="json")
    await session.commit()
    return success_body(data, request_id(request))


@router.delete("")
async def delete_me(request: Request, user: User = Depends(current_user), session: AsyncSession = Depends(get_session),
                    now: datetime = Depends(get_now), identity: IIdentityProvider = Depends(get_identity_provider)):
    """Delete (anonymise) the signed-in account. See accounts.delete_account."""
    old_uid = await accounts.delete_account(session, user, now)
    await session.commit()
    try:
        await identity.delete_login(old_uid)
    except Exception:  # the account is already anonymised; a leftover provider login cannot reach it
        log.warning("Could not remove the provider login of a deleted account", exc_info=True)
    return success_body({"deleted": True}, request_id(request))


@router.put("/push-token")
async def put_push_token(body: PushTokenRequest, request: Request, user: User = Depends(current_user),
                         session: AsyncSession = Depends(get_session)):
    """Register this phone for notifications (Task-3.8, FR14-02)."""
    await accounts.save_push_token(session, user, body.device_id, body.token, body.platform)
    await session.commit()
    return success_body({"registered": True}, request_id(request))


@router.get("/emergency-contacts")
async def get_emergency_contacts(request: Request, user: User = Depends(current_user),
                                 session: AsyncSession = Depends(get_session)):
    """People told when you raise an SOS (Task-3.5, FR12)."""
    return success_body(await contacts.list_contacts(session, user), request_id(request))


@router.put("/emergency-contacts")
async def put_emergency_contacts(body: EmergencyContactsInput, request: Request, user: User = Depends(current_user),
                                 session: AsyncSession = Depends(get_session)):
    """Replace the whole list (at most 3, in order)."""
    data = await contacts.replace_contacts(session, user, [c.model_dump() for c in body.contacts])
    await session.commit()
    return success_body(data, request_id(request))


def _profile_out(profile: DriverProfile, vehicle) -> dict:
    return DriverProfileOut(user_id=profile.user_id, verification_status=profile.verification_status,
                            vehicle=VehicleIO(make_model=vehicle.make_model, colour=vehicle.colour,
                                              plate=vehicle.plate, seats=vehicle.seats,
                                              engine_cc=vehicle.engine_cc)).model_dump(mode="json")


@router.get("/driver-profile")
async def get_driver_profile(request: Request, user: User = Depends(current_user),
                             session: AsyncSession = Depends(get_session)):
    profile = await session.get(DriverProfile, user.id)
    vehicle = await accounts.active_vehicle(session, user.id)
    if profile is None or vehicle is None:
        raise AppError(ErrorCode.NOT_FOUND, "No driver profile yet.")
    return success_body(_profile_out(profile, vehicle), request_id(request))


@router.put("/driver-profile")
async def put_driver_profile(body: DriverProfileInput, request: Request, user: User = Depends(current_user),
                             session: AsyncSession = Depends(get_session)):
    v = body.vehicle
    profile, vehicle = await accounts.upsert_driver_profile(session, user, v.make_model, v.colour, v.plate, v.seats,
                                                            v.engine_cc)
    data = _profile_out(profile, vehicle)
    await session.commit()
    return success_body(data, request_id(request))


class DocumentUploadRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    kind: Literal["cnic_front", "cnic_back", "licence", "vehicle_registration"]
    content_type: str = Field(max_length=40)


class DocumentsSubmitRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    cnic_number: str = Field(min_length=13, max_length=15)
    licence_number: str = Field(min_length=3, max_length=30)
    documents: dict[str, str]


@router.get("/driver-documents")
async def get_driver_documents(request: Request, user: User = Depends(current_user),
                               session: AsyncSession = Depends(get_session)):
    """Verification status and which documents are on file (Task-2.2, FR02)."""
    return success_body(await verification.driver_status(session, user), request_id(request))


@router.post("/driver-documents/upload-url")
async def document_upload_url(body: DocumentUploadRequest, request: Request, user: User = Depends(current_user),
                              session: AsyncSession = Depends(get_session), storage=Depends(get_storage),
                              now: datetime = Depends(get_now)):
    """A 15-minute pre-signed URL for one document (FR02-01). PUT the compressed file to it."""
    return success_body(await verification.upload_url(session, storage, user, body.kind, body.content_type, now),
                        request_id(request))


@router.post("/driver-documents/submit")
async def submit_driver_documents(body: DocumentsSubmitRequest, request: Request, user: User = Depends(current_user),
                                  session: AsyncSession = Depends(get_session), storage=Depends(get_storage),
                                  now: datetime = Depends(get_now)):
    """Send the uploaded set for review: status becomes pending (UC02 step 3)."""
    data = await verification.submit(session, storage, user, body.cnic_number, body.licence_number, body.documents,
                                     now)
    await session.commit()
    return success_body(data, request_id(request))
