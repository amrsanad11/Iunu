from typing import TYPE_CHECKING, Optional
import datetime
from sqlalchemy import DateTime, String, Text, ForeignKeyConstraint, Index, text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.dialects.postgresql import UUID
from uuid import uuid4
from .base import Base
if TYPE_CHECKING:
    from .users import Users


class Carts(Base):
    __tablename__ = 'carts'
    __table_args__ = (
        ForeignKeyConstraint(['user_id'], ['users.id'],
                             ondelete='CASCADE', name='carts_user_id_fkey'),
        Index('idx_carts_user_id', 'user_id', unique=True)
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True , nullable=False, default=uuid4)
    user_id: Mapped[str] = mapped_column(UUID(as_uuid=True), nullable=False)
    items: Mapped[Optional[str]] = mapped_column(
        Text)  # PostgreSQL يستخدم Text
    created_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
    updated_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))

    user: Mapped['Users'] = relationship('Users', back_populates='carts')
