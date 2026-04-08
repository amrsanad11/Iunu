"""fix categories id default

Revision ID: ed6c0588fff6
Revises: 83f519438ce5
Create Date: 2026-03-22 17:47:31.392497

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'ed6c0588fff6'
down_revision: Union[str, None] = '83f519438ce5'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade():
    op.execute('CREATE EXTENSION IF NOT EXISTS "pgcrypto";')
    op.alter_column(
        'categories',
        'id',
        server_default=sa.text('gen_random_uuid()')
    )

def downgrade():
    op.alter_column(
        'categories',
        'id',
        server_default=None
    )