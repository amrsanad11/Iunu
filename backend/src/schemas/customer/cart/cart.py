# schemas/schemas_customer/cart/cart.py
from pydantic import BaseModel
from typing import Optional, List, Literal
from datetime import datetime
import decimal


class CartItemData(BaseModel):
    """Individual cart item"""

    product_id: str
    variant_id: Optional[str] = None
    quantity: int
    price: decimal.Decimal


class AddToCartRequest(BaseModel):
    product_id: str
    variant_id: Optional[str] = None
    quantity: int = 1


class UpdateCartItemRequest(BaseModel):
    quantity: int


class CartItemResponse(BaseModel):
    product_id: str
    product_name: str
    product_image: Optional[str] = None
    variant_id: Optional[str] = None
    variant_name: Optional[str] = None
    quantity: int
    price: decimal.Decimal
    subtotal: decimal.Decimal
    in_stock: bool


class CartResponse(BaseModel):
    id: str
    user_id: str
    items: List[CartItemResponse]
    total_items: int
    subtotal: decimal.Decimal
    created_at: datetime
    updated_at: Optional[datetime] = None
    tax: Optional[decimal.Decimal] = None
    shipping: Optional[decimal.Decimal] = None
    total: Optional[decimal.Decimal] = None


class CartSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: CartResponse


class CartFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
