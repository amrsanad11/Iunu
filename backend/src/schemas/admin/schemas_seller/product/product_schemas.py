from pydantic import BaseModel, Field, field_validator
from typing import Optional, List, Literal
from datetime import datetime
from decimal import Decimal


# ============= Request Schemas =============

class CreateProductRequest(BaseModel):
    """Schema for creating a new product"""
    name: str = Field(..., min_length=3, max_length=500,
                      description="Product name")
    description: str = Field(..., min_length=10,
                             description="Product description")
    short_description: Optional[str] = Field(
        None, max_length=500, description="Short description")
    price: Decimal = Field(..., gt=0, description="Product price")
    compare_at_price: Optional[Decimal] = Field(
        None, gt=0, description="Compare at price")
    cost_price: Optional[Decimal] = Field(None, gt=0, description="Cost price")
    stock: int = Field(..., ge=0, alias="quantity",
                       description="Stock quantity")
    low_stock_threshold: Optional[int] = Field(
        10, ge=0, description="Low stock threshold")
    category_id: str = Field(..., description="Category ID")
    brand: Optional[str] = Field(
        None, max_length=255, description="Brand name")
    tags: Optional[str] = Field(None, description="Comma-separated tags")
    sku: Optional[str] = Field(None, max_length=100, description="SKU")
    barcode: Optional[str] = Field(None, max_length=100, description="Barcode")
    weight: Optional[Decimal] = Field(None, gt=0, description="Weight in kg")
    dimensions: Optional[str] = Field(None, description="Dimensions (LxWxH)")
    video_url: Optional[str] = Field(
        None, max_length=500, description="Video URL")
    specifications: Optional[str] = Field(
        None, description="Product specifications (JSON)")
    meta_title: Optional[str] = Field(
        None, max_length=255, description="SEO meta title")
    meta_description: Optional[str] = Field(
        None, max_length=500, description="SEO meta description")
    meta_keywords: Optional[str] = Field(None, description="SEO keywords")
    is_featured: Optional[bool] = Field(
        False, description="Is featured product")
    is_new: Optional[bool] = Field(False, description="Is new product")
    is_on_sale: Optional[bool] = Field(False, description="Is on sale")

    class Config:
        populate_by_name = True


class UpdateProductRequest(BaseModel):
    """Schema for updating a product"""
    name: Optional[str] = Field(None, min_length=3, max_length=500)
    description: Optional[str] = Field(None, min_length=10)
    short_description: Optional[str] = Field(None, max_length=500)
    price: Optional[Decimal] = Field(None, gt=0)
    compare_at_price: Optional[Decimal] = Field(None, gt=0)
    cost_price: Optional[Decimal] = Field(None, gt=0)
    stock: Optional[int] = Field(None, ge=0, alias="quantity")
    low_stock_threshold: Optional[int] = Field(None, ge=0)
    category_id: Optional[str] = None
    brand: Optional[str] = Field(None, max_length=255)
    tags: Optional[str] = None
    sku: Optional[str] = Field(None, max_length=100)
    barcode: Optional[str] = Field(None, max_length=100)
    weight: Optional[Decimal] = Field(None, gt=0)
    dimensions: Optional[str] = None
    video_url: Optional[str] = Field(None, max_length=500)
    specifications: Optional[str] = None
    meta_title: Optional[str] = Field(None, max_length=255)
    meta_description: Optional[str] = Field(None, max_length=500)
    meta_keywords: Optional[str] = None
    is_featured: Optional[bool] = None
    is_new: Optional[bool] = None
    is_on_sale: Optional[bool] = None

    class Config:
        populate_by_name = True


class ProductFilterRequest(BaseModel):
    """Schema for filtering products"""
    search: Optional[str] = Field(
        None, description="Search in name, description")
    category_id: Optional[str] = None
    status: Optional[Literal["draft", "active",
                             "out_of_stock", "discontinued"]] = None
    is_featured: Optional[bool] = None
    is_new: Optional[bool] = None
    is_on_sale: Optional[bool] = None
    min_price: Optional[Decimal] = Field(None, ge=0)
    max_price: Optional[Decimal] = Field(None, ge=0)
    min_stock: Optional[int] = Field(None, ge=0)
    max_stock: Optional[int] = Field(None, ge=0)
    page: int = Field(1, ge=1, description="Page number")
    limit: int = Field(20, ge=1, le=100, description="Items per page")
    sort_by: Optional[Literal["created_at", "name",
                              "price", "stock", "sales_count"]] = "created_at"
    sort_order: Optional[Literal["asc", "desc"]] = "desc"


class BulkUpdateStatusRequest(BaseModel):
    """Schema for bulk updating product status"""
    product_ids: List[str] = Field(..., min_length=1,
                                   description="List of product IDs")
    status: Literal["draft", "active", "out_of_stock",
                    "discontinued"] = Field(..., description="New status")


# ============= Response Schemas =============

class ProductResponse(BaseModel):
    """Schema for single product response"""
    id: str
    seller_id: str
    name: str
    slug: str
    description: Optional[str]
    short_description: Optional[str]
    price: Decimal
    compare_at_price: Optional[Decimal]
    cost_price: Optional[Decimal]
    sku: Optional[str]
    barcode: Optional[str]
    quantity: Optional[int]
    low_stock_threshold: Optional[int]
    category_id: Optional[str]
    brand: Optional[str]
    tags: Optional[str]
    images: Optional[List[str]]  # Will be split from comma-separated string
    video_url: Optional[str]
    has_variants: Optional[bool]
    variants: Optional[str]
    specifications: Optional[str]
    meta_title: Optional[str]
    meta_description: Optional[str]
    meta_keywords: Optional[str]
    status: Optional[str]
    is_featured: Optional[bool]
    is_new: Optional[bool]
    is_on_sale: Optional[bool]
    weight: Optional[Decimal]
    dimensions: Optional[str]
    views_count: Optional[int]
    sales_count: Optional[int]
    rating_average: Optional[Decimal]
    rating_count: Optional[int]
    created_at: datetime
    updated_at: Optional[datetime]
    published_at: Optional[datetime]

    class Config:
        from_attributes = True


class ProductListItem(BaseModel):
    """Schema for product in list view"""
    id: str
    name: str
    slug: str
    price: Decimal
    quantity: Optional[int]
    status: Optional[str]
    images: Optional[List[str]]
    sales_count: Optional[int]
    rating_average: Optional[Decimal]
    created_at: datetime

    class Config:
        from_attributes = True


class ProductListResponse(BaseModel):
    """Schema for product list response"""
    status: Literal["success"]
    message: str
    data: dict


class ProductStatsResponse(BaseModel):
    """Schema for product statistics"""
    status: Literal["success"]
    message: str
    data: dict


class ProductStatusResponse(BaseModel):
    """Schema for product status update response"""
    status: Literal["success"]
    message: str
    data: Optional[dict] = None


class ProductCreateResponse(BaseModel):
    """Schema for product creation response"""
    status: Literal["success"]
    message: str
    data: dict
