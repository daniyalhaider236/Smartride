"""No-show risk per ride and mitigation steps; two new notification kinds (Task-5.7, FR07).

Revision ID: a7c3e9f1b5d8
Revises: f6a2b8c4d0e9
Create Date: 2026-12-08
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "a7c3e9f1b5d8"
down_revision: str | Sequence[str] | None = "f6a2b8c4d0e9"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

OLD = "kind IN ('confirm_reminder','assignment','safety_alert','sos_alert','sos_sms')"
NEW = ("kind IN ('confirm_reminder','assignment','safety_alert','sos_alert','sos_sms',"
       "'noshow_reminder','standby_alert')")


def upgrade() -> None:
    op.create_table(
        "ride_risks",
        sa.Column("ride_id", postgresql.UUID(as_uuid=True),
                  sa.ForeignKey("daily_ride_instances.id", ondelete="CASCADE"), primary_key=True),
        sa.Column("p_no_show", sa.Float(), nullable=False),
        sa.Column("model", sa.String(40), nullable=False),
        sa.Column("rain_known", sa.Boolean(), nullable=False, server_default=sa.text("false")),
        sa.Column("computed_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("reminder_sent_at", sa.DateTime(timezone=True)),
        sa.Column("confirmed_at", sa.DateTime(timezone=True)),
        sa.Column("standby_driver_id", postgresql.UUID(as_uuid=True),
                  sa.ForeignKey("users.id", ondelete="SET NULL")),
        sa.Column("standby_alerted_at", sa.DateTime(timezone=True)),
    )
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", NEW)


def downgrade() -> None:
    op.execute("DELETE FROM outbox WHERE kind IN ('noshow_reminder', 'standby_alert')")
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", OLD)
    op.drop_table("ride_risks")
