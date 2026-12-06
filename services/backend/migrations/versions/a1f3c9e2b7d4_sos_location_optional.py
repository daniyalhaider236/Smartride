"""SOS location optional: an alert must be saved even without a GPS fix (Phase F3).

Revision ID: a1f3c9e2b7d4
Revises: d8be48c6e683
Create Date: 2026-12-06
"""

from collections.abc import Sequence

from alembic import op

revision: str = "a1f3c9e2b7d4"
down_revision: str | Sequence[str] | None = "d8be48c6e683"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    # Relaxing a constraint is backward compatible (DDR-0001 expand step).
    op.execute("ALTER TABLE safety_events ALTER COLUMN location DROP NOT NULL")


def downgrade() -> None:
    op.execute("DELETE FROM safety_events WHERE location IS NULL")
    op.execute("ALTER TABLE safety_events ALTER COLUMN location SET NOT NULL")
