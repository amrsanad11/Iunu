from typing import TYPE_CHECKING, Optional, List
import datetime
from sqlalchemy import DateTime, Integer, String, Text, Boolean, ForeignKeyConstraint, Index, text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .base import Base
if TYPE_CHECKING:
    from .products import Products


class Categories(Base):
    __tablename__ = "categories"
    __table_args__ = (
        ForeignKeyConstraint(
            ["parent_id"], ["categories.id"],
            ondelete="SET NULL", onupdate="CASCADE",
            name="categories_parent_id_fkey"
        ),
        Index("idx_categories_slug", "slug", unique=True),
        Index("idx_categories_id", "id")
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True , server_default=text('gen_random_uuid()'))
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    slug: Mapped[str] = mapped_column(String(255), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text)
    parent_id: Mapped[Optional[str]] = mapped_column(UUID(as_uuid=True))
    image_url: Mapped[Optional[str]] = mapped_column(String(500))
    icon: Mapped[Optional[str]] = mapped_column(String(100))
    sort_order: Mapped[Optional[int]] = mapped_column(
        Integer, server_default=text('0'))
    is_active: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('TRUE'))
    created_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
    updated_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))

    parent: Mapped[Optional['Categories']] = relationship(
        'Categories', remote_side=[id], back_populates='parent_reverse')
    parent_reverse: Mapped[List['Categories']] = relationship(
        'Categories', remote_side=[parent_id], back_populates='parent')
    products: Mapped[List['Products']] = relationship(
        'Products', back_populates='category')
