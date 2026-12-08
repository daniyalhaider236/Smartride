"""Create or reset dispatcher console accounts from the command line (Task-4.8).

    python -m app.admin_cli create-staff --email you@example.com --name "Your Name" --role safety_officer

The password is typed at a hidden prompt (twice) and only its scrypt hash is stored; nobody else sees it.
"""

import argparse
import asyncio
import getpass
import sys
import uuid

from sqlalchemy import func, select

from app.core.db import get_sessionmaker
from app.db.models import StaffUser
from app.domain.auth import staff as staff_auth


async def create(email: str, name: str, role: str, password: str) -> str:
    async with get_sessionmaker()() as s:
        existing = (await s.execute(select(StaffUser).where(func.lower(StaffUser.email) == email.lower()))).scalar_one_or_none()
        if existing:
            existing.password_hash, existing.role, existing.display_name = staff_auth.hash_password(password), role, name
            existing.is_active, existing.failed_logins, existing.locked_until = True, 0, None
            await s.commit()
            return "updated"
        s.add(StaffUser(id=uuid.uuid4(), email=email.lower(), display_name=name, role=role,
                        password_hash=staff_auth.hash_password(password)))
        await s.commit()
        return "created"


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("create-staff", help="create or reset a console account")
    c.add_argument("--email", required=True)
    c.add_argument("--name", required=True)
    c.add_argument("--role", required=True, choices=staff_auth.ROLES)
    args = ap.parse_args(argv)
    pw = getpass.getpass("Password (at least 10 characters): ")
    if len(pw) < staff_auth.MIN_PASSWORD or pw != getpass.getpass("Same password again: "):
        print("Passwords must match and be at least 10 characters.", file=sys.stderr)
        return 1
    print(f"Account {asyncio.run(create(args.email, args.name, args.role, pw))}: {args.email} ({args.role})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
