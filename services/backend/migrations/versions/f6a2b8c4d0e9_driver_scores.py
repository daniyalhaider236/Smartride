"""Nightly driver score cache (Task-5.3; AIDR-0002 §2.3 shadow mode).

Revision ID: f6a2b8c4d0e9
Revises: e5f1a3b9c7d2
Create Date: 2026-12-08
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "f6a2b8c4d0e9"
down_revision: str | Sequence[str] | None = "e5f1a3b9c7d2"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "driver_scores",
        sa.Column("driver_id", postgresql.UUID(as_uuid=True),
                  sa.ForeignKey("driver_profiles.user_id", ondelete="CASCADE"), primary_key=True),
        sa.Column("n_trips", sa.Integer(), nullable=False),
        sa.Column("completion_rate", sa.Float(), nullable=False),
        sa.Column("punctuality", sa.Float(), nullable=False),
        sa.Column("rating", sa.Float(), nullable=False),
        sa.Column("incidents_per_10", sa.Float(), nullable=False),
        sa.Column("late_cancels_per_10", sa.Float(), nullable=False),
        sa.Column("ml_p", sa.Float(), nullable=False),
        sa.Column("alpha", sa.Float(), nullable=False),
        sa.Column("model_version", sa.String(40), nullable=False),
        sa.Column("computed_at", sa.DateTime(timezone=True), nullable=False),
    )


def downgrade() -> None:
    op.drop_table("driver_scores")
