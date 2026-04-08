"""add is_active to products

Revision ID: 634370558fac
Revises: 2b1e53981b36
Create Date: 2026-03-22 17:10:41.073249

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '634370558fac'
down_revision: Union[str, None] = '2b1e53981b36'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # 👇 عرف الـ enum الأول
    product_status = sa.Enum('draft', 'active', name='product_status')
    product_status.create(op.get_bind())

    # 👇 بعد كده استخدمه
    op.add_column('products', sa.Column('is_active', sa.Boolean(), server_default=sa.text('TRUE'), nullable=False))

    op.add_column(
        'products',
        sa.Column(
            'status',
            product_status,
            server_default='active',
            nullable=False
        )
    )

    op.add_column('products', sa.Column('short_description', sa.Text(), nullable=True))
    op.add_column('products', sa.Column('compare_at_price', sa.Numeric(precision=10, scale=2), nullable=True))
    op.add_column('products', sa.Column('brand', sa.String(length=255), nullable=True))
    op.add_column('products', sa.Column('tags', sa.String(length=255), nullable=True))
    op.add_column('products', sa.Column('sku', sa.String(length=255), nullable=True))
    op.add_column('products', sa.Column('weight', sa.Numeric(precision=10, scale=2), nullable=True))
    op.add_column('products', sa.Column('barcode', sa.String(length=255), nullable=True))
    op.add_column('products', sa.Column('video_url', sa.String(length=500), nullable=True))

def downgrade() -> None:
    product_status = sa.Enum('draft', 'active', name='product_status')

    op.drop_column('products', 'video_url')
    op.drop_column('products', 'barcode')
    op.drop_column('products', 'weight')
    op.drop_column('products', 'sku')
    op.drop_column('products', 'tags')
    op.drop_column('products', 'brand')
    op.drop_column('products', 'compare_at_price')
    op.drop_column('products', 'short_description')
    op.drop_column('products', 'status')
    op.drop_column('products', 'is_active')

    # 👇 امسح الـ enum في الآخر
    product_status.drop(op.get_bind())