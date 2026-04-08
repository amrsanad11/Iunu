# schemas/schemas_customer/wishlist/wishlist.py
from pydantic import BaseModel
from typing import Optional, List, Literal
from datetime import datetime
import decimal
from uuid import UUID

class AddToWishlistRequest(BaseModel):
    product_id: UUID


class WishlistItemResponse(BaseModel):
    id: UUID
    product_id: Optional[UUID] = None
    product_name: Optional[str] = None
    product_slug: Optional[str] = None
    product_image: Optional[str] = None
    price: Optional[decimal.Decimal] = None
    compare_at_price: Optional[decimal.Decimal] = None
    is_on_sale: Optional[bool] = None    
    in_stock: Optional[bool] = None
    rating_average: Optional[decimal.Decimal] = None
    rating_count: Optional[int] = None
    created_at: Optional[datetime] = None


class WishlistResponse(BaseModel):
    items: List[WishlistItemResponse]
    total: int


class WishlistSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: WishlistResponse


class WishlistFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
