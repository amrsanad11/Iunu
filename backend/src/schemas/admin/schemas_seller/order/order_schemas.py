from pydantic import BaseModel, Field, field_validator
from typing import Optional, List, Literal
from datetime import datetime
from decimal import Decimal


# ============= Request Schemas =============

class OrderFilterRequest(BaseModel):
    """Schema for filtering orders"""
    status: Optional[Literal["pending", "confirmed", "processing", "shipped",
                             "out_for_delivery", "delivered", "cancelled", "refunded"]] = None
    payment_status: Optional[Literal["pending", "paid",
                                     "failed", "refunded", "partially_refunded"]] = None
    payment_method: Optional[Literal["paymob", "cod", "stripe", "tabby",
                                     "tamara", "hyperpay", "paytabs", "fawry", "wallet"]] = None
    search: Optional[str] = Field(
        None, description="Search by order number or customer name")
    date_from: Optional[datetime] = Field(None, description="Filter from date")
    date_to: Optional[datetime] = Field(None, description="Filter to date")
    page: int = Field(1, ge=1, description="Page number")
    limit: int = Field(20, ge=1, le=100, description="Items per page")
    sort_by: Optional[Literal["created_at",
                              "total_amount", "status"]] = "created_at"
    sort_order: Optional[Literal["asc", "desc"]] = "desc"


class ConfirmOrderRequest(BaseModel):
    """Schema for confirming an order"""
    estimated_delivery_date: Optional[datetime] = Field(
        None, description="Estimated delivery date")
    admin_notes: Optional[str] = Field(None, description="Internal notes")


class ShipOrderRequest(BaseModel):
    """Schema for shipping an order"""
    tracking_number: str = Field(..., min_length=3,
                                 max_length=100, description="Tracking number")
    tracking_url: Optional[str] = Field(
        None, max_length=500, description="Tracking URL")
    estimated_delivery_date: Optional[datetime] = Field(
        None, description="Estimated delivery date")


class CancelOrderRequest(BaseModel):
    """Schema for cancelling an order"""
    reason: Optional[str] = Field(None, min_length=10, max_length=500,
                        description="Cancellation reason")
    refund: Optional[bool] = Field(False, description="Whether to refund the order")


# ============= Response Schemas =============

class OrderItemResponse(BaseModel):
    """Schema for order item"""
    product_id: str
    product_name: str
    product_image: Optional[str]
    quantity: int
    price: Decimal
    total: Decimal

    class Config:
        from_attributes = True


class ShippingAddressResponse(BaseModel):
    """Schema for shipping address"""
    full_name: str
    phone: str
    address_line1: str
    address_line2: Optional[str]
    city: str
    state: Optional[str]
    postal_code: Optional[str]
    country: str


class OrderResponse(BaseModel):
    """Schema for single order response"""
    id: str
    order_number: str
    customer_id: str
    seller_id: Optional[str]
    status: str
    payment_status: Optional[str]
    payment_method: str
    items: List[OrderItemResponse]
    subtotal: Decimal
    discount_amount: Optional[Decimal]
    tax_amount: Optional[Decimal]
    shipping_cost: Optional[Decimal]
    total_amount: Decimal
    coupon_code: Optional[str]
    coupon_discount: Optional[Decimal]
    shipping_address: ShippingAddressResponse
    billing_address: Optional[dict]
    tracking_number: Optional[str]
    tracking_url: Optional[str]
    estimated_delivery_date: Optional[datetime]
    customer_notes: Optional[str]
    admin_notes: Optional[str]
    created_at: datetime
    updated_at: Optional[datetime]
    confirmed_at: Optional[datetime]
    shipped_at: Optional[datetime]
    delivered_at: Optional[datetime]
    cancelled_at: Optional[datetime]

    class Config:
        from_attributes = True


class OrderListItem(BaseModel):
    """Schema for order in list view"""
    id: str
    order_number: str
    customer_id: str
    status: str
    payment_status: Optional[str]
    payment_method: str
    total_amount: Decimal
    created_at: datetime

    class Config:
        from_attributes = True


class OrderListResponse(BaseModel):
    """Schema for order list response"""
    status: Literal["success"]
    message: str
    data: dict


class OrderDetailResponse(BaseModel):
    """Schema for order detail response"""
    status: Literal["success"]
    message: str
    data: OrderResponse


class OrderStatusResponse(BaseModel):
    """Schema for order status update response"""
    status: Literal["success"]
    message: str
    data: Optional[dict] = None


class OrderStatsResponse(BaseModel):
    """Schema for order statistics"""
    status: Literal["success"]
    message: str
    data: dict
