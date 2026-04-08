from typing import TYPE_CHECKING, Optional
import datetime
import decimal
from sqlalchemy import (
    DateTime,
    Text,
    String,
    Enum,
    ForeignKey,
    Index,
    Integer,
    Boolean,
    Numeric,
    text,
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .base import Base

if TYPE_CHECKING:
    from .categories import Categories
    from .users import Users
    from .reviews import Reviews
    from .wishlists import Wishlists


class Products(Base):
    __tablename__ = "products"

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True , server_default=text("gen_random_uuid()"))

    seller_id: Mapped[str] = mapped_column(
        UUID(as_uuid=True), ForeignKey("users.id"), nullable=False
    )

    category_id: Mapped[Optional[str]] = mapped_column(
        UUID(as_uuid=True), ForeignKey("categories.id")
    )

    name: Mapped[str] = mapped_column(String(500), nullable=False)
    slug: Mapped[str] = mapped_column(String(500), unique=True, index=True)
    price: Mapped[decimal.Decimal] = mapped_column(Numeric(10, 2), nullable=False)

    description: Mapped[Optional[str]] = mapped_column(Text)
    images: Mapped[Optional[str]] = mapped_column(Text)

    quantity: Mapped[int] = mapped_column(Integer, server_default=text("0"))

    # ***************** New fields for product *****************
    # new columns

    is_active: Mapped[bool] = mapped_column(Boolean, server_default=text("TRUE"))
    status: Mapped[str] = mapped_column(
        Enum("draft", "active", name="product_status"), server_default="active"
    )

    short_description: Mapped[Optional[str]] = mapped_column(Text)

    compare_at_price: Mapped[Optional[decimal.Decimal]] = mapped_column(Numeric(10, 2))

    brand: Mapped[Optional[str]] = mapped_column(String(255))

    tags: Mapped[Optional[str]] = mapped_column(String(255))

    sku: Mapped[Optional[str]] = mapped_column(String(255))

    weight: Mapped[Optional[decimal.Decimal]] = mapped_column(Numeric(10, 2))

    barcode: Mapped[Optional[str]] = mapped_column(String(255))

    video_url: Mapped[Optional[str]] = mapped_column(String(500))
    
    # ***************** end of new fields **********************

    is_featured: Mapped[bool] = mapped_column(Boolean, server_default=text("FALSE"))

    created_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=text("NOW()")
    )

    updated_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=text("NOW()"),
        onupdate=datetime.datetime.utcnow,
    )

    category: Mapped[Optional["Categories"]] = relationship(
        "Categories", back_populates="products"
    )

    seller: Mapped["Users"] = relationship("Users", back_populates="products")

    reviews: Mapped[list["Reviews"]] = relationship("Reviews", back_populates="product")

    wishlists: Mapped[list["Wishlists"]] = relationship(
        "Wishlists", back_populates="product"
    )
