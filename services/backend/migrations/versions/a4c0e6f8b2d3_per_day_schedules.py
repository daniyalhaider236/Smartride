"""Per-day commute times and driver windows (Task-3.12, FR03).

Revision ID: a4c0e6f8b2d3
Revises: f3b9d5e7a1c2
Create Date: 2026-12-09
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "a4c0e6f8b2d3"
down_revision: str | Sequence[str] | None = "f3b9d5e7a1c2"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

UUID = postgresql.UUID(as_uuid=True)


def upgrade() -> None:
    op.create_table(
        "commute_day_times",
        sa.Column("subscription_id", UUID, sa.ForeignKey("recurring_subscriptions.id", ondelete="CASCADE"),
                  primary_key=True),
        sa.Column("weekday", sa.SmallInteger(), primary_key=True, comment="0 = Monday"),
        sa.Column("outbound_time", sa.Time(), nullable=False),
        sa.Column("return_time", sa.Time()),
        sa.CheckConstraint("weekday BETWEEN 0 AND 6", name="ck_day_times_weekday"),
        sa.CheckConstraint("return_time IS NULL OR return_time > outbound_time", name="ck_day_times_order"),
    )
    op.create_table(
        "availability_day_windows",
        sa.Column("availability_id", UUID, sa.ForeignKey("driver_availability.id", ondelete="CASCADE"),
                  primary_key=True),
        sa.Column("weekday", sa.SmallInteger(), primary_key=True, comment="0 = Monday"),
        sa.Column("outbound_start", sa.Time(), nullable=False),
        sa.Column("outbound_end", sa.Time(), nullable=False),
        sa.Column("return_start", sa.Time()),
        sa.Column("return_end", sa.Time()),
        sa.CheckConstraint("weekday BETWEEN 0 AND 6", name="ck_day_windows_weekday"),
        sa.CheckConstraint("outbound_start < outbound_end", name="ck_day_windows_outbound"),
        sa.CheckConstraint("(return_start IS NULL AND return_end IS NULL) OR return_start < return_end",
                           name="ck_day_windows_return"),
    )


def downgrade() -> None:
    op.drop_table("availability_day_windows")
    op.drop_table("commute_day_times")
