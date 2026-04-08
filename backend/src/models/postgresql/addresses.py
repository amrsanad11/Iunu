from typing import Optional
import datetime
import decimal

from sqlalchemy import CHAR, DateTime, ForeignKeyConstraint, Index, String, text, Boolean, Numeric
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .base import Base


class Addresses(Base):
    __tablename__ = 'addresses'
    __table_args__ = (
        ForeignKeyConstraint(['user_id'], ['users.id'],
                             ondelete='CASCADE', name='addresses_ibfk_1'),
        Index('idx_address_user', 'user_id'),
        Index(
            'uq_user_default_address',
            'user_id',
            unique=True,
            postgresql_where=text('is_default = TRUE')
        ),
    )

    id: Mapped[str] = mapped_column(CHAR(36), primary_key=True)
    user_id: Mapped[str] = mapped_column(CHAR(36), nullable=False)
    full_name: Mapped[str] = mapped_column(String(255), nullable=False)
    phone: Mapped[str] = mapped_column(String(20), nullable=False)
    street: Mapped[str] = mapped_column(String(500), nullable=False)
    city: Mapped[str] = mapped_column(String(100), nullable=False)
    country: Mapped[str] = mapped_column(String(100), nullable=False)
    label: Mapped[Optional[str]] = mapped_column(String(50))
    state: Mapped[Optional[str]] = mapped_column(String(100))
    postal_code: Mapped[Optional[str]] = mapped_column(String(20))
    latitude: Mapped[Optional[decimal.Decimal]] = mapped_column(Numeric)
    longitude: Mapped[Optional[decimal.Decimal]] = mapped_column(Numeric)
    is_default: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('FALSE'))
    created_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
    updated_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))

    user: Mapped['Users'] = relationship('Users', back_populates='addresses')
