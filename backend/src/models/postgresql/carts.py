from typing import Optional
import datetime
from sqlalchemy import CHAR, DateTime, String, Text, ForeignKeyConstraint, Index, text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .base import Base

class Carts(Base):
    __tablename__ = 'carts'
    __table_args__ = (
        ForeignKeyConstraint(['user_id'], ['users.id'], ondelete='CASCADE', name='carts_user_id_fkey'),
        Index('idx_carts_user_id', 'user_id', unique=True)
    )

    id: Mapped[str] = mapped_column(CHAR(36), primary_key=True)
    user_id: Mapped[str] = mapped_column(CHAR(36), nullable=False)
    items: Mapped[Optional[str]] = mapped_column(Text)  # PostgreSQL يستخدم Text
    created_at: Mapped[datetime.datetime] = mapped_column(DateTime(timezone=True), server_default=text('NOW()'))
    updated_at: Mapped[datetime.datetime] = mapped_column(DateTime(timezone=True), server_default=text('NOW()'))

    user: Mapped['Users'] = relationship('Users', back_populates='carts')
