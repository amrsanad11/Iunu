from typing import Optional
import datetime
from sqlalchemy import CHAR, DateTime, Index, text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.schema import ForeignKeyConstraint
from .base import Base

class Wishlists(Base):
    __tablename__ = 'wishlists'
    __table_args__ = (
        ForeignKeyConstraint(['product_id'], ['products.id'], name='wishlists_ibfk_2'),
        ForeignKeyConstraint(['user_id'], ['users.id'], name='wishlists_ibfk_1'),
        Index('idx_wishlist_product', 'product_id'),
        Index('idx_wishlist_user', 'user_id'),
        Index('idx_wishlist_unique', 'user_id', 'product_id', unique=True)  # يمنع تكرار نفس المنتج في نفس قائمة المستخدم
    )

    id: Mapped[str] = mapped_column(CHAR(36), primary_key=True)
    user_id: Mapped[str] = mapped_column(CHAR(36), nullable=False)
    product_id: Mapped[str] = mapped_column(CHAR(36), nullable=False)
    created_at: Mapped[Optional[datetime.datetime]] = mapped_column(DateTime(timezone=True), server_default=text('NOW()'))

    product: Mapped['Products'] = relationship('Products', back_populates='wishlists')
    user: Mapped['Users'] = relationship('Users', back_populates='wishlists')
