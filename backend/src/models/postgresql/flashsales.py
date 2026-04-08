from typing import Optional
import datetime
import decimal
from sqlalchemy import DateTime, String, Text, Boolean, Integer, Numeric, text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column
from .base import Base


class FlashSales(Base):
    __tablename__ = 'flash_sales'

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    discount_percentage: Mapped[decimal.Decimal] = mapped_column(
        Numeric(5, 2), nullable=False)
    starts_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), nullable=False)
    ends_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text)
    product_ids: Mapped[Optional[str]] = mapped_column(
        Text)  # LONGTEXT -> Text
    quantity_limit: Mapped[Optional[int]] = mapped_column(Integer)
    per_user_limit: Mapped[Optional[int]] = mapped_column(
        Integer, server_default=text('1'))
    is_active: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('TRUE'))
    created_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
    updated_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
