"""Driver onboarding and document verification (Task-2.2; documentation FR02-01..03, UC02, TC-02).

Driver side: pre-signed upload URL per document, then one submit with the identity fields -> status `pending`.
Staff side: pending queue, case view (CNIC number masked), audited reveal of a scan or the CNIC number, approve or
reject with a canned reason. The driver hears the outcome through the outbox.

Invariants (project profile section 7, DDR-0001 §2.3): scans are private and reachable only through a fresh
15-minute signed URL; the `sensitive_access_log` row is committed before a scan URL or the CNIC number leaves the
server; only safety officers and super admins reveal or decide; storage keys are server-made under the driver's own
prefix, so a driver cannot submit someone else's object.
"""

import re
import uuid
from datetime import datetime, timedelta

from sqlalchemy import func, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import DriverDocument, DriverProfile, SensitiveAccessLog, StaffUser, User
from app.services import accounts, outbox
from app.services.admin import REVEAL_ROLES
from app.services.trips import first_name

KINDS = ("cnic_front", "cnic_back", "licence", "vehicle_registration")
KIND_LABEL = {"cnic_front": "CNIC (front)", "cnic_back": "CNIC (back)", "licence": "Driving licence",
              "vehicle_registration": "Vehicle registration"}
# sensitive_access_log.resource_type per document kind (FR02-03)
RESOURCE = {"cnic_front": "CNIC_IMAGE", "cnic_back": "CNIC_IMAGE", "licence": "LICENSE_IMAGE",
            "vehicle_registration": "VEHICLE_DOCUMENT"}
CONTENT_TYPES = {"image/jpeg": "jpg", "image/png": "png", "image/webp": "webp", "application/pdf": "pdf"}
MAX_BYTES = 500 * 1024  # FR02-01: compressed below 500 KB
URL_TTL_S = 15 * 60     # project profile section 7: 15-minute pre-signed URLs
# Genesis Q1.9 gives three examples; the complete catalogue is still open in the documentation (Reconciliation E2).
REJECTIONS = {"CNIC_EXPIRED": "CNIC expired", "VEHICLE_MISMATCH": "Vehicle model mismatch",
              "LICENCE_BLURRY": "Blurry licence scan"}
CNIC = re.compile(r"^\d{13}$")


def mask_cnic(n: str | None) -> str | None:
    return None if not n else f"{n[:5]}-*******-{n[-1]}"


async def _profile(session: AsyncSession, user_id: uuid.UUID, lock: bool = False) -> DriverProfile:
    q = select(DriverProfile).where(DriverProfile.user_id == user_id)
    p = (await session.execute(q.with_for_update() if lock else q)).scalar_one_or_none()
    if p is None:
        raise AppError(ErrorCode.DRIVER_PROFILE_REQUIRED, "Add your vehicle first, then your documents.")
    return p


async def upload_url(session: AsyncSession, storage, user: User, kind: str, content_type: str,
                     now: datetime) -> dict:
    p = await _profile(session, user.id)
    if p.verification_status in ("pending", "approved"):
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "Your documents are already "
                       + ("under review." if p.verification_status == "pending" else "approved."))
    if kind not in KINDS:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Unknown document.", {"kind": kind})
    if content_type not in CONTENT_TYPES:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Upload a JPEG, PNG, WebP or PDF.", {"allowed": list(CONTENT_TYPES)})
    key = f"drivers/{user.id}/{kind}/{uuid.uuid4().hex}.{CONTENT_TYPES[content_type]}"
    return {"key": key, "upload_url": await storage.presign_upload(key, content_type, URL_TTL_S),
            "expires_at": (now + timedelta(seconds=URL_TTL_S)).isoformat(), "max_bytes": MAX_BYTES}


async def submit(session: AsyncSession, storage, user: User, cnic_number: str, licence_number: str,
                 documents: dict[str, str], now: datetime) -> dict:
    p = await _profile(session, user.id, lock=True)
    if p.verification_status in ("pending", "approved"):
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "Your documents are already "
                       + ("under review." if p.verification_status == "pending" else "approved."))
    cnic = re.sub(r"\D", "", cnic_number)
    if not CNIC.match(cnic):
        raise AppError(ErrorCode.VALIDATION_ERROR, "Enter the 13 digits of your CNIC.")
    missing = [k for k in KINDS if k not in documents]
    if missing:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Some documents are missing.", {"missing": missing})
    rows = []
    for kind, key in documents.items():
        if kind not in KINDS or not key.startswith(f"drivers/{user.id}/{kind}/"):
            raise AppError(ErrorCode.VALIDATION_ERROR, "That upload does not belong to you.", {"kind": kind})
        size = await storage.size(key)
        if size is None:
            raise AppError(ErrorCode.VALIDATION_ERROR, f"{KIND_LABEL[kind]} was not uploaded.", {"kind": kind})
        if size > MAX_BYTES:
            raise AppError(ErrorCode.VALIDATION_ERROR, f"{KIND_LABEL[kind]} is larger than 500 KB.", {"kind": kind})
        ext = key.rsplit(".", 1)[-1]
        ct = next(c for c, e in CONTENT_TYPES.items() if e == ext)
        rows.append(DriverDocument(id=uuid.uuid4(), driver_id=user.id, kind=kind, storage_key=key, content_type=ct,
                                   size_bytes=size, status="submitted"))
    await session.execute(update(DriverDocument).where(DriverDocument.driver_id == user.id,
                                                       DriverDocument.status == "submitted")
                          .values(status="superseded"))
    session.add_all(rows)
    p.cnic_number, p.licence_number = cnic, licence_number.strip()[:30]
    p.verification_status, p.submitted_at = "pending", now
    p.reviewed_at = p.reviewed_by = p.rejection_code = None
    await session.flush()
    return await driver_status(session, user)


async def driver_status(session: AsyncSession, user: User) -> dict:
    p = await _profile(session, user.id)
    docs = (await session.execute(select(DriverDocument.kind).where(
        DriverDocument.driver_id == user.id, DriverDocument.status == "submitted"))).scalars().all()
    return {"status": p.verification_status, "submitted_at": p.submitted_at.isoformat() if p.submitted_at else None,
            "rejection_code": p.rejection_code, "rejection_reason": REJECTIONS.get(p.rejection_code or ""),
            "documents": sorted(docs), "required": list(KINDS)}


# ---------------------------------------------------------------- staff console

async def queue(session: AsyncSession, status: str) -> list[dict]:
    rows = (await session.execute(
        select(DriverProfile, User).join(User, User.id == DriverProfile.user_id)
        .where(DriverProfile.verification_status == status)
        .order_by(DriverProfile.submitted_at.nulls_last(), DriverProfile.user_id).limit(500))).all()
    return [{"driver_id": str(p.user_id), "name": u.display_name or first_name(u), "status": p.verification_status,
             "submitted_at": p.submitted_at.isoformat() if p.submitted_at else None} for p, u in rows]


async def case(session: AsyncSession, driver_id: uuid.UUID) -> dict:
    row = (await session.execute(select(DriverProfile, User).join(User, User.id == DriverProfile.user_id)
                                 .where(DriverProfile.user_id == driver_id))).first()
    if row is None:
        raise AppError(ErrorCode.NOT_FOUND, "Driver not found.")
    p, u = row
    vehicle = await accounts.active_vehicle(session, driver_id)
    docs = (await session.execute(select(DriverDocument).where(
        DriverDocument.driver_id == driver_id, DriverDocument.status == "submitted")
        .order_by(DriverDocument.kind))).scalars().all()
    reviewer = await session.get(StaffUser, p.reviewed_by) if p.reviewed_by else None
    return {
        "driver_id": str(driver_id), "name": u.display_name or first_name(u), "status": p.verification_status,
        "submitted_at": p.submitted_at.isoformat() if p.submitted_at else None,
        "fields": {"cnic_number": mask_cnic(p.cnic_number), "licence_number": p.licence_number,
                   "vehicle": None if vehicle is None else {"make_model": vehicle.make_model, "colour": vehicle.colour,
                                                            "plate": vehicle.plate, "seats": vehicle.seats}},
        "documents": [{"id": str(d.id), "kind": d.kind, "label": KIND_LABEL[d.kind], "size_bytes": d.size_bytes,
                       "content_type": d.content_type} for d in docs],
        "reviewed_at": p.reviewed_at.isoformat() if p.reviewed_at else None,
        "reviewed_by": reviewer.display_name if reviewer else None,
        "rejection_code": p.rejection_code, "rejection_reasons": REJECTIONS,
    }


def _may_review(actor: StaffUser) -> None:
    if actor.role not in REVEAL_ROLES:
        raise AppError(ErrorCode.FORBIDDEN, "Your role cannot review driver documents. Ask a safety officer.")


def _reason(reason: str) -> str:
    if not reason.strip():
        raise AppError(ErrorCode.VALIDATION_ERROR, "Give a reason for the reveal.")
    return reason.strip()[:255]


async def reveal_document(session: AsyncSession, storage, actor: StaffUser, driver_id: uuid.UUID,
                          document_id: uuid.UUID, reason: str) -> dict:
    _may_review(actor)
    why = _reason(reason)
    d = await session.get(DriverDocument, document_id)
    if d is None or d.driver_id != driver_id:
        raise AppError(ErrorCode.NOT_FOUND, "Document not found.")
    session.add(SensitiveAccessLog(id=uuid.uuid4(), actor_id=actor.id, target_user_id=driver_id,
                                   resource_type=RESOURCE[d.kind], access_reason=why))
    await session.commit()  # the audit row is durable before the URL leaves the server
    return {"url": await storage.presign_download(d.storage_key, URL_TTL_S), "content_type": d.content_type,
            "expires_in_s": URL_TTL_S}


async def reveal_cnic(session: AsyncSession, actor: StaffUser, driver_id: uuid.UUID, reason: str) -> dict:
    _may_review(actor)
    why = _reason(reason)
    p = await session.get(DriverProfile, driver_id)
    if p is None or not p.cnic_number:
        raise AppError(ErrorCode.NOT_FOUND, "No CNIC number on file.")
    session.add(SensitiveAccessLog(id=uuid.uuid4(), actor_id=actor.id, target_user_id=driver_id,
                                   resource_type="CNIC", access_reason=why))
    await session.commit()
    n = p.cnic_number
    return {"cnic_number": f"{n[:5]}-{n[5:12]}-{n[12]}"}


async def decide(session: AsyncSession, actor: StaffUser, driver_id: uuid.UUID, approve: bool,
                 rejection_code: str | None, now: datetime) -> dict:
    _may_review(actor)
    p = await _profile(session, driver_id, lock=True)
    if p.verification_status != "pending":
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "This driver is not waiting for review.",
                       {"status": p.verification_status})
    if not approve and rejection_code not in REJECTIONS:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Choose a rejection reason.", {"allowed": list(REJECTIONS)})
    p.verification_status = "approved" if approve else "rejected"
    p.reviewed_at, p.reviewed_by = now, actor.id
    p.rejection_code = None if approve else rejection_code
    if approve:
        title, body = "You're verified", "Your documents were approved. You can now be matched with riders."
    else:
        title = "Documents need another look"
        body = f"{REJECTIONS[rejection_code]}. Open SmartRide to upload new documents."
    await outbox.enqueue(session, driver_id, "verification", title, body,
                         f"verification:{driver_id}:{now.isoformat()}", {"route": "/home"})
    await session.flush()
    return await case(session, driver_id)


async def pending_count(session: AsyncSession) -> int:
    return (await session.execute(select(func.count()).select_from(DriverProfile).where(
        DriverProfile.verification_status == "pending"))).scalar_one()
