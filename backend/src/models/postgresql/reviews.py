from typing import TYPE_CHECKING, Optional
import datetime
from sqlalchemy import (DateTime, Text, String,
                        ForeignKeyConstraint, Index, INTEGER, text, Boolean)

from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.dialects.postgresql import UUID
from .base import Base
if TYPE_CHECKING:
    from .orders import Orders
    from .products import Products
    from .users import Users


class Reviews(Base):
    __tablename__ = 'reviews'
    __table_args__ = (
        ForeignKeyConstraint(['order_id'], ['orders.id'],
                             name='reviews_ibfk_3'),
        ForeignKeyConstraint(
            ['product_id'], ['products.id'], name='reviews_ibfk_1'),
        ForeignKeyConstraint(['user_id'], ['users.id'], name='reviews_ibfk_2'),
        Index('idx_reviews_order', 'order_id'),
        Index('idx_reviews_product', 'product_id'),
        Index('idx_reviews_user', 'user_id')
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    product_id: Mapped[str] = mapped_column(UUID(as_uuid=True), nullable=False)
    user_id: Mapped[str] = mapped_column(UUID(as_uuid=True), nullable=False)
    rating: Mapped[int] = mapped_column(INTEGER(), nullable=False)
    order_id: Mapped[Optional[str]] = mapped_column(UUID(as_uuid=True))
    title: Mapped[Optional[str]] = mapped_column(String(255))
    comment: Mapped[Optional[str]] = mapped_column(Text)
    images: Mapped[Optional[str]] = mapped_column(Text)
    is_verified_purchase: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('FALSE'))
    is_approved: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('TRUE'))
    helpful_count: Mapped[Optional[int]] = mapped_column(
        INTEGER(), server_default=text('0'))
    created_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
    updated_at: Mapped[Optional[datetime.datetime]] = mapped_column(DateTime(
        timezone=True), server_default=text('NOW()'), onupdate=datetime.datetime.utcnow)

    order: Mapped[Optional['Orders']] = relationship(
        'Orders', back_populates='reviews')
    product: Mapped['Products'] = relationship(
        'Products', back_populates='reviews')
    user: Mapped['Users'] = relationship('Users', back_populates='reviews')
