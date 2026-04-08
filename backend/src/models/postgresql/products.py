from typing import Optional
import datetime, decimal
from sqlalchemy import CHAR, DateTime, Text, String, Enum, ForeignKeyConstraint, Index, Double, INTEGER, LONGTEXT, TINYINT, text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .base import Base

class Products(Base):
    __tablename__ = 'products'
    __table_args__ = (
        ForeignKeyConstraint(['category_id'], ['categories.id'], name='products_ibfk_2'),
        ForeignKeyConstraint(['seller_id'], ['users.id'], name='products_ibfk_1'),
        Index('idx_products_category', 'category_id'),
        Index('idx_products_name', 'name'),
        Index('idx_products_sku', 'sku', unique=True),
        Index('idx_products_slug', 'slug', unique=True),
        Index('idx_products_seller', 'seller_id')
    )

    id: Mapped[str] = mapped_column(CHAR(36), primary_key=True)
    seller_id: Mapped[str] = mapped_column(CHAR(36), nullable=False)
    name: Mapped[str] = mapped_column(String(500), nullable=False)
    slug: Mapped[str] = mapped_column(String(500), nullable=False)
    price: Mapped[decimal.Decimal] = mapped_column(Double(asdecimal=True), nullable=False)
    created_at: Mapped[datetime.datetime] = mapped_column(DateTime(timezone=True), nullable=False, server_default=text('NOW()'))
    description: Mapped[Optional[str]] = mapped_column(Text)
    short_description: Mapped[Optional[str]] = mapped_column(String(500))
    compare_at_price: Mapped[Optional[decimal.Decimal]] = mapped_column(Double(asdecimal=True))
    cost_price: Mapped[Optional[decimal.Decimal]] = mapped_column(Double(asdecimal=True))
    sku: Mapped[Optional[str]] = mapped_column(String(100))
    barcode: Mapped[Optional[str]] = mapped_column(String(100))
    quantity: Mapped[Optional[int]] = mapped_column(INTEGER(11), server_default=text('0'))
    low_stock_threshold: Mapped[Optional[int]] = mapped_column(INTEGER(11), server_default=text('10'))
    category_id: Mapped[Optional[str]] = mapped_column(CHAR(36))
    brand: Mapped[Optional[str]] = mapped_column(String(255))
    tags: Mapped[Optional[str]] = mapped_column(LONGTEXT)
    images: Mapped[Optional[str]] = mapped_column(LONGTEXT)
    video_url: Mapped[Optional[str]] = mapped_column(String(500))
    has_variants: Mapped[Optional[int]] = mapped_column(TINYINT(1), server_default=text('0'))
    variants: Mapped[Optional[str]] = mapped_column(LONGTEXT)
    specifications: Mapped[Optional[str]] = mapped_column(LONGTEXT)
    meta_title: Mapped[Optional[str]] = mapped_column(String(255))
    meta_description: Mapped[Optional[str]] = mapped_column(String(500))
    meta_keywords: Mapped[Optional[str]] = mapped_column(LONGTEXT)
    status: Mapped[Optional[str]] = mapped_column(
        Enum('draft', 'active', 'out_of_stock', 'discontinued', name='products_status_enum', native_enum=False),
        server_default=text("'draft'")
    )
    is_featured: Mapped[Optional[int]] = mapped_column(TINYINT(1), server_default=text('0'))
    is_new: Mapped[Optional[int]] = mapped_column(TINYINT(1), server_default=text('0'))
    is_on_sale: Mapped[Optional[int]] = mapped_column(TINYINT(1), server_default=text('0'))
    weight: Mapped[Optional[decimal.Decimal]] = mapped_column(Double(asdecimal=True))
    dimensions: Mapped[Optional[str]] = mapped_column(LONGTEXT)
    embedding_vector: Mapped[Optional[str]] = mapped_column(LONGTEXT)
    ai_generated_tags: Mapped[Optional[str]] = mapped_column(LONGTEXT)
    views_count: Mapped[Optional[int]] = mapped_column(INTEGER(11), server_default=text('0'))
    sales_count: Mapped[Optional[int]] = mapped_column(INTEGER(11), server_default=text('0'))
    rating_average: Mapped[Optional[decimal.Decimal]] = mapped_column(Double(asdecimal=True), server_default=text('0'))
    rating_count: Mapped[Optional[int]] = mapped_column(INTEGER(11), server_default=text('0'))
    updated_at: Mapped[Optional[datetime.datetime]] = mapped_column(DateTime(timezone=True), server_default=text('NOW()'), onupdate=datetime.datetime.utcnow)
    published_at: Mapped[Optional[datetime.datetime]] = mapped_column(DateTime(timezone=True))

    category: Mapped[Optional['Categories']] = relationship('Categories', back_populates='products')
    seller: Mapped['Users'] = relationship('Users', back_populates='products')
    reviews: Mapped[list['Reviews']] = relationship('Reviews', back_populates='product')
    wishlists: Mapped[list['Wishlists']] = relationship('Wishlists', back_populates='product')
