from typing import Optional
import datetime
from sqlalchemy import CHAR, DateTime, Integer, String, Text, Enum, Boolean, text , Index
from sqlalchemy.orm import Mapped, mapped_column
from .base import Base

class Banners(Base):
    __tablename__ = 'banners'

    id: Mapped[str] = mapped_column(CHAR(36), primary_key=True)
    title: Mapped[str] = mapped_column(String(255), nullable=False)
    image_url: Mapped[str] = mapped_column(String(500), nullable=False)
    type: Mapped[str] = mapped_column(
        Enum('home', 'category', 'product', 'external', name="banner_type_enum"), 
        nullable=False, 
        server_default=text("'home'")
    )
    order_index: Mapped[int] = mapped_column(Integer, nullable=False, server_default=text('0'))
    is_active: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=text('TRUE'))
    description: Mapped[Optional[str]] = mapped_column(Text)
    link_url: Mapped[Optional[str]] = mapped_column(String(500))
    created_at: Mapped[datetime.datetime] = mapped_column(DateTime(timezone=True), server_default=text('NOW()'))
    updated_at: Mapped[datetime.datetime] = mapped_column(DateTime(timezone=True), server_default=text('NOW()'))

    __table_args__ = (
        Index('idx_banner_type', 'type'),
    )
