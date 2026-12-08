"""Driver document verification: submitted fields, review outcome, documents, a notification kind
(Task-2.2, FR02).

Revision ID: c9e5a1b3d7f2
Revises: b8d4f0a2c6e1
Create Date: 2026-12-08
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "c9e5a1b3d7f2"
down_revision: str | Sequence[str] | None = "b8d4f0a2c6e1"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

OLD = ("kind IN ('confirm_reminder','assignment','safety_alert','sos_alert','sos_sms',"
       "'noshow_reminder','standby_alert','driver_check','backup_offer','driver_changed','offer_closed')")
NEW = ("kind IN ('confirm_reminder','assignment','safety_alert','sos_alert','sos_sms',"
       "'noshow_reminder','standby_alert','driver_check','backup_offer','driver_changed','offer_closed',"
       "'verification')")
UUID = postgresql.UUID(as_uuid=True)
TS = sa.DateTime(timezone=True)


def upgrade() -> None:
    op.add_column("driver_profiles", sa.Column("cnic_number", sa.String(13)))
    op.add_column("driver_profiles", sa.Column("licence_number", sa.String(30)))
    op.add_column("driver_profiles", sa.Column("submitted_at", TS))
    op.add_column("driver_profiles", sa.Column("reviewed_at", TS))
    op.add_column("driver_profiles",
                  sa.Column("reviewed_by", UUID, sa.ForeignKey("staff_users.id", ondelete="SET NULL")))
    op.add_column("driver_profiles", sa.Column("rejection_code", sa.String(30)))
    op.create_table(
        "driver_documents",
        sa.Column("id", UUID, primary_key=True),
        sa.Column("driver_id", UUID, sa.ForeignKey("driver_profiles.user_id", ondelete="CASCADE"), nullable=False,
                  index=True),
        sa.Column("kind", sa.String(20), nullable=False),
        sa.Column("storage_key", sa.String(200), nullable=False, unique=True),
        sa.Column("content_type", sa.String(40), nullable=False),
        sa.Column("size_bytes", sa.Integer(), nullable=False),
        sa.Column("status", sa.String(10), nullable=False, server_default="submitted"),
        sa.Column("created_at", TS, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint("kind IN ('cnic_front','cnic_back','licence','vehicle_registration')", name="ck_doc_kind"),
        sa.CheckConstraint("status IN ('submitted','superseded')", name="ck_doc_status"),
    )
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", NEW)


def downgrade() -> None:
    op.execute("DELETE FROM outbox WHERE kind = 'verification'")
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", OLD)
    op.drop_table("driver_documents")
    for c in ("rejection_code", "reviewed_by", "reviewed_at", "submitted_at", "licence_number", "cnic_number"):
        op.drop_column("driver_profiles", c)
