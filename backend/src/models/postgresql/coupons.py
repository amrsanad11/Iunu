from typing import Optional
import datetime
import decimal
from sqlalchemy import DateTime, String, Index, Boolean, Integer, Numeric, text
from sqlalchemy.orm import Mapped, mapped_column
from sqlalchemy.dialects.postgresql import UUID
from .base import Base


class Coupons(Base):
    __tablename__ = 'coupons'
    __table_args__ = (
        Index('idx_coupons_code', 'code', unique=True),
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    code: Mapped[str] = mapped_column(String(50), nullable=False)
    discount_type: Mapped[str] = mapped_column(String(20), nullable=False)
    discount_value: Mapped[decimal.Decimal] = mapped_column(
        Numeric(10, 2), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(String(500))
    min_purchase_amount: Mapped[Optional[decimal.Decimal]] = mapped_column(
        Numeric(10, 2), server_default=text('0'))
    max_discount_amount: Mapped[Optional[decimal.Decimal]] = mapped_column(
        Numeric(10, 2))
    usage_limit: Mapped[Optional[int]] = mapped_column(Integer)
    usage_count: Mapped[Optional[int]] = mapped_column(
        Integer, server_default=text('0'))
    per_user_limit: Mapped[Optional[int]] = mapped_column(
        Integer, server_default=text('1'))
    is_active: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('TRUE'))
    valid_from: Mapped[Optional[datetime.datetime]
                       ] = mapped_column(DateTime(timezone=True))
    valid_until: Mapped[Optional[datetime.datetime]
                        ] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
    updated_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
