# schemas/schemas_customer/order/order.py
from pydantic import BaseModel
from typing import Optional, List, Literal
from datetime import datetime
import decimal
import uuid

class OrderItemData(BaseModel):
    product_id: uuid.UUID
    product_name: Optional[str] = None
    quantity: int
    price: Optional[decimal.Decimal] = None
    subtotal: Optional[decimal.Decimal] = None


class CreateOrderRequest(BaseModel):
    address_id: uuid.UUID
    payment_method: Literal["paymob", "cod", "stripe", "tabby",
                            "tamara", "hyperpay", "paytabs", "fawry", "wallet"]
    coupon_code: Optional[str] = None
    customer_notes: Optional[str] = None
    items: List[OrderItemData]


class CancelOrderRequest(BaseModel):
    reason: str


class ConfirmDeliveryRequest(BaseModel):
    otp_code: str


class OrderItemResponse(BaseModel):
    product_id: uuid.UUID
    product_name: Optional[str] = None
    product_image: Optional[str] = None
    variant_id: Optional[uuid.UUID] = None
    variant_name: Optional[str] = None
    quantity: int
    price: decimal.Decimal
    subtotal: decimal.Decimal


class OrderResponse(BaseModel):
    id: uuid.UUID
    order_number: str
    customer_id: uuid.UUID
    seller_id: Optional[uuid.UUID] = None
    delivery_agent_id: Optional[uuid.UUID] = None
    status: str
    payment_method: str
    payment_status: str
    items: List[OrderItemResponse]
    subtotal: decimal.Decimal
    discount_amount: decimal.Decimal
    tax_amount: decimal.Decimal
    shipping_cost: decimal.Decimal
    total_amount: decimal.Decimal
    shipping_address: dict
    billing_address: Optional[dict] = None
    coupon_code: Optional[str] = None
    coupon_discount: decimal.Decimal
    customer_notes: Optional[str] = None
    tracking_number: Optional[str] = None
    tracking_url: Optional[str] = None
    estimated_delivery_date: Optional[datetime] = None
    delivered_at: Optional[datetime] = None
    created_at: datetime
    updated_at: Optional[datetime] = None
    confirmed_at: Optional[datetime] = None
    shipped_at: Optional[datetime] = None
    cancelled_at: Optional[datetime] = None


class OrderListResponse(BaseModel):
    orders: List[OrderResponse]
    total: int


class OrderStatusHistoryItem(BaseModel):
    status: str
    notes: Optional[str] = None
    changed_by: Optional[str] = None
    created_at: datetime


class OrderTrackingResponse(BaseModel):
    order_number: str
    current_status: str
    history: List[OrderStatusHistoryItem]
    estimated_delivery: Optional[datetime] = None


class OrderSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: OrderResponse


class OrderListSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: OrderListResponse


class OrderTrackingSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: OrderTrackingResponse


class OrderFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
