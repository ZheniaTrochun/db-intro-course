"""add surname to users

Revision ID: 7759bc8324f8
Revises: 26e844a88d15
Create Date: 2026-12-17 11:13:20.582924

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '7759bc8324f8'
down_revision: Union[str, Sequence[str], None] = '26e844a88d15'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    op.add_column(
        'users',
        sa.Column('surname', sa.String(length=256), nullable=True),
    )


def downgrade() -> None:
    """Downgrade schema."""
    op.drop_column('users', 'surname')
