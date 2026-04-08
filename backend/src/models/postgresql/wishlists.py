from typing import TYPE_CHECKING, Optional
import datetime
from sqlalchemy import DateTime, Index, text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.schema import ForeignKeyConstraint
from .base import Base
if TYPE_CHECKING:
    from .products import Products
    from .users import Users


class Wishlists(Base):
    __tablename__ = 'wishlists'
    __table_args__ = (
        ForeignKeyConstraint(
            ['product_id'], ['products.id'], name='wishlists_ibfk_2'),
        ForeignKeyConstraint(['user_id'], ['users.id'],
                             name='wishlists_ibfk_1'),
        Index('idx_wishlist_product', 'product_id'),
        Index('idx_wishlist_user', 'user_id'),
        # يمنع تكرار نفس المنتج في نفس قائمة المستخدم
        Index('idx_wishlist_unique', 'user_id', 'product_id', unique=True)
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    user_id: Mapped[str] = mapped_column(UUID(as_uuid=True), nullable=False)
    product_id: Mapped[str] = mapped_column(UUID(as_uuid=True), nullable=False)
    created_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))

    product: Mapped['Products'] = relationship(
        'Products', back_populates='wishlists')
    user: Mapped['Users'] = relationship('Users', back_populates='wishlists')
