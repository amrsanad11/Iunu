from pydantic import BaseModel
from typing import Optional
from datetime import datetime
from typing import Literal
import decimal
from sqlalchemy.orm import relationship

class GetProductsRequest(BaseModel):
    product_id: Optional[int] = None
    category_id: Optional[int] = None
    brand: Optional[str] = None
    tags: Optional[str] = None
    page: Optional[int] = None
    limit: Optional[int] = None
    sort_by: Optional[str] = None
    sort_order: Optional[str] = None
    search: Optional[str] = None
    min_price: Optional[float] = None
    max_price: Optional[float] = None
    min_rating: Optional[float] = None
    max_rating: Optional[float] = None
    is_new: Optional[bool] = None
    is_on_sale: Optional[bool] = None
    is_featured: Optional[bool] = None
    is_top_rated: Optional[bool] = None
    is_best_seller: Optional[bool] = None
    is_top_seller: Optional[bool] = None


class GetProductsResponse(BaseModel):
    id: str
    seller_id: str
    name: str
    slug: str
    price: decimal.Decimal
    created_at: datetime
    description: Optional[str]
    short_description: Optional[str]
    compare_at_price: Optional[decimal.Decimal]
    cost_price: Optional[decimal.Decimal]
    sku: Optional[str]
    barcode: Optional[str]
    quantity: Optional[int]
    low_stock_threshold: Optional[int]
    category_id: Optional[str]
    brand: Optional[str]
    tags: Optional[str]
    images: Optional[str]
    video_url: Optional[str]
    has_variants: Optional[int]
    variants: Optional[str]
    specifications: Optional[str]
    meta_title: Optional[str]
    meta_description: Optional[str]
    meta_keywords: Optional[str]
    status: Optional[str]
    is_featured: Optional[int]
    is_new: Optional[int]
    is_on_sale: Optional[int]
    weight: Optional[decimal.Decimal]
    dimensions: Optional[str]
    # embedding_vector: Optional[str]
    # ai_generated_tags: Optional[str]
    views_count: Optional[int]
    sales_count: Optional[int]
    rating_average: Optional[decimal.Decimal]
    rating_count: Optional[int]
    # updated_at: Optional[datetime]
    # published_at: Optional[datetime]

    # category: Optional["Categories"] = relationship(
    #     "Categories", back_populates="products"
    # )
    # seller: Optional["Users"] = relationship(
    #     "Users", back_populates="products")
    # reviews: Optional[list["Reviews"]] = relationship(
    #     "Reviews", back_populates="product"
    # )
    # wishlists: Optional[list["Wishlists"]] = relationship(
    #     "Wishlists", back_populates="product"
    # )


class GetProductsSuccess(BaseModel):
    status: Literal["success"]
    message: Literal["Products successful"]
    data: list[GetProductsResponse]


class GetProductsFailed(BaseModel):
    status: Literal["failed"]
    message: Literal["Products failed"]
