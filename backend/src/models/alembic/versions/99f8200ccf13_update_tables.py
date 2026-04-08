"""update tables

Revision ID: 99f8200ccf13
Revises: ed6c0588fff6
Create Date: 2026-04-06 18:13:05.112954
"""

from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa

# revision identifiers, used by Alembic.
revision: str = '99f8200ccf13'
down_revision: Union[str, None] = 'ed6c0588fff6'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # 🔥 تحويل items إلى JSONB بشكل آمن
    op.execute("""
        ALTER TABLE orders 
        ALTER COLUMN items 
        TYPE JSONB 
        USING 
        CASE 
            WHEN items IS NULL OR items = '' THEN '{}'::jsonb
            ELSE items::jsonb
        END
    """)

    # 🔥 تحويل shipping_address إلى JSONB بشكل آمن
    op.execute("""
        ALTER TABLE orders 
        ALTER COLUMN shipping_address 
        TYPE JSONB 
        USING 
        CASE 
            WHEN shipping_address IS NULL OR shipping_address = '' THEN '{}'::jsonb
            ELSE shipping_address::jsonb
        END
    """)


def downgrade() -> None:
    # 🔙 رجوع items إلى TEXT
    op.execute("""
        ALTER TABLE orders 
        ALTER COLUMN items 
        TYPE TEXT 
        USING items::text
    """)

    # 🔙 رجوع shipping_address إلى TEXT
    op.execute("""
        ALTER TABLE orders 
        ALTER COLUMN shipping_address 
        TYPE TEXT 
        USING shipping_address::text
    """)