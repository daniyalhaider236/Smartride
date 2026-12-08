"""Automated driver reassignment: route confirmation, escalation state, offers, four notification kinds
(Task-5.8, FR08).

Revision ID: b8d4f0a2c6e1
Revises: a7c3e9f1b5d8
Create Date: 2026-12-08
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "b8d4f0a2c6e1"
down_revision: str | Sequence[str] | None = "a7c3e9f1b5d8"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

OLD = ("kind IN ('confirm_reminder','assignment','safety_alert','sos_alert','sos_sms',"
       "'noshow_reminder','standby_alert')")
NEW = ("kind IN ('confirm_reminder','assignment','safety_alert','sos_alert','sos_sms',"
       "'noshow_reminder','standby_alert','driver_check','backup_offer','driver_changed','offer_closed')")
UUID = postgresql.UUID(as_uuid=True)


def upgrade() -> None:
    op.add_column("trips", sa.Column("route_confirmed_at", sa.DateTime(timezone=True)))
    op.create_table(
        "trip_reassignments",
        sa.Column("id", UUID, primary_key=True),
        sa.Column("trip_id", UUID, sa.ForeignKey("trips.id", ondelete="CASCADE"), nullable=False, unique=True),
        sa.Column("primary_driver_id", UUID, sa.ForeignKey("users.id"), nullable=False),
        sa.Column("pickup_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("state", sa.String(16), nullable=False),
        sa.Column("primary_alerted_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("backups_queried_at", sa.DateTime(timezone=True)),
        sa.Column("surge_at", sa.DateTime(timezone=True)),
        sa.Column("closed_at", sa.DateTime(timezone=True)),
        sa.Column("new_driver_id", UUID, sa.ForeignKey("users.id")),
        sa.Column("log", postgresql.JSONB(), nullable=False, server_default=sa.text("'[]'::jsonb")),
        sa.CheckConstraint("state IN ('primary_alerted','backups_queried','surge','reassigned','primary_resumed',"
                           "'unfilled')", name="ck_reassign_state"),
    )
    op.create_table(
        "reassignment_offers",
        sa.Column("id", UUID, primary_key=True),
        sa.Column("reassignment_id", UUID, sa.ForeignKey("trip_reassignments.id", ondelete="CASCADE"),
                  nullable=False, index=True),
        sa.Column("driver_id", UUID, sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True),
        sa.Column("tier", sa.String(6), nullable=False),
        sa.Column("rank", sa.SmallInteger(), nullable=False),
        sa.Column("score", sa.Float()),
        sa.Column("distance_m", sa.Float()),
        sa.Column("offered_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("responded_at", sa.DateTime(timezone=True)),
        sa.Column("response", sa.String(9)),
        sa.CheckConstraint("tier IN ('backup','surge')", name="ck_offer_tier"),
        sa.CheckConstraint("response IS NULL OR response IN ('accepted','declined','withdrawn')",
                           name="ck_offer_response"),
        sa.UniqueConstraint("reassignment_id", "driver_id", name="uq_offer_driver"),
    )
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", NEW)


def downgrade() -> None:
    op.execute("DELETE FROM outbox WHERE kind IN ('driver_check','backup_offer','driver_changed','offer_closed')")
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", OLD)
    op.drop_table("reassignment_offers")
    op.drop_table("trip_reassignments")
    op.drop_column("trips", "route_confirmed_at")
