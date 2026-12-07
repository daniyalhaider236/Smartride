"""Emergency contacts (Task-3.5, FR12): up to 3 people told when this user raises an SOS."""

import re
import uuid

from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.envelope import AppError, ErrorCode
from app.db.models import EmergencyContact, User

MAX_CONTACTS = 3
E164 = re.compile(r"^\+[1-9]\d{7,14}$")


def _view(c: EmergencyContact) -> dict:
    return {"name": c.name, "phone_e164": c.phone_e164}


async def list_contacts(session: AsyncSession, user: User) -> list[dict]:
    rows = (await session.execute(select(EmergencyContact).where(EmergencyContact.user_id == user.id)
                                  .order_by(EmergencyContact.position))).scalars().all()
    return [_view(c) for c in rows]


async def replace_contacts(session: AsyncSession, user: User, contacts: list[dict]) -> list[dict]:
    """Replace the whole list (order kept). Validates count, names and phone numbers."""
    if len(contacts) > MAX_CONTACTS:
        raise AppError(ErrorCode.VALIDATION_ERROR, f"Add at most {MAX_CONTACTS} emergency contacts.")
    seen = set()
    for c in contacts:
        if not E164.match(c["phone_e164"]):
            raise AppError(ErrorCode.VALIDATION_ERROR, "Enter phone numbers in full, like +923001234567.")
        if c["phone_e164"] == user.phone_e164:
            raise AppError(ErrorCode.VALIDATION_ERROR, "An emergency contact cannot be your own number.")
        if c["phone_e164"] in seen:
            raise AppError(ErrorCode.VALIDATION_ERROR, "Each emergency contact needs a different number.")
        seen.add(c["phone_e164"])
    await session.execute(delete(EmergencyContact).where(EmergencyContact.user_id == user.id))
    for i, c in enumerate(contacts, start=1):
        session.add(EmergencyContact(id=uuid.uuid4(), user_id=user.id, position=i, name=c["name"].strip(),
                                     phone_e164=c["phone_e164"]))
    await session.flush()
    return await list_contacts(session, user)
