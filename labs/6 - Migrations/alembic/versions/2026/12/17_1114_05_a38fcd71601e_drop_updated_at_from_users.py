"""drop updated_at from users

Revision ID: a38fcd71601e
Revises: 7759bc8324f8
Create Date: 2026-12-17 11:14:05.193822

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'a38fcd71601e'
down_revision: Union[str, Sequence[str], None] = '7759bc8324f8'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    op.drop_column('users', 'updated_at')


def downgrade() -> None:
    """Downgrade schema."""
    op.add_column(
        'users',
        sa.Column(
            'updated_at',
            sa.DateTime(timezone=True),
            server_default=sa.text('now()'),
            nullable=False,
        ),
    )
