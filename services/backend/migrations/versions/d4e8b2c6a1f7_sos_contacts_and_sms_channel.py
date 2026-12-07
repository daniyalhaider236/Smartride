"""Emergency contacts, and an SMS channel on the outbox for SOS fanout (Task-3.5).

Revision ID: d4e8b2c6a1f7
Revises: c3d9a7e5f2b1
Create Date: 2026-12-08
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "d4e8b2c6a1f7"
down_revision: str | Sequence[str] | None = "c3d9a7e5f2b1"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

OLD_KINDS = "kind IN ('confirm_reminder','assignment','safety_alert')"
NEW_KINDS = "kind IN ('confirm_reminder','assignment','safety_alert','sos_alert','sos_sms')"


def upgrade() -> None:
    op.create_table(
        "emergency_contacts",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True, server_default=sa.text("gen_random_uuid()")),
        sa.Column("user_id", postgresql.UUID(as_uuid=True), sa.ForeignKey("users.id", ondelete="CASCADE"),
                  nullable=False),
        sa.Column("position", sa.SmallInteger(), nullable=False),
        sa.Column("name", sa.String(40), nullable=False),
        sa.Column("phone_e164", sa.String(20), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.CheckConstraint("position BETWEEN 1 AND 3", name="ck_emergency_contacts_position"),
        sa.UniqueConstraint("user_id", "position", name="uq_emergency_contacts_user_position"),
    )
    op.create_index("ix_emergency_contacts_user_id", "emergency_contacts", ["user_id"])
    # Expand step: new optional columns; existing rows are push rows.
    op.add_column("outbox", sa.Column("channel", sa.String(5), nullable=False, server_default="push"))
    op.add_column("outbox", sa.Column("phone", sa.String(20)))
    op.alter_column("outbox", "user_id", nullable=True)
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", NEW_KINDS)
    op.create_check_constraint(
        "ck_outbox_recipient", "outbox",
        "(channel = 'push' AND user_id IS NOT NULL) OR (channel = 'sms' AND phone IS NOT NULL)")


def downgrade() -> None:
    op.execute("DELETE FROM outbox WHERE channel = 'sms' OR kind IN ('sos_alert', 'sos_sms')")
    op.drop_constraint("ck_outbox_recipient", "outbox", type_="check")
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", OLD_KINDS)
    op.alter_column("outbox", "user_id", nullable=False)
    op.drop_column("outbox", "phone")
    op.drop_column("outbox", "channel")
    op.drop_table("emergency_contacts")
