# apps/plaza_customer/order/orders.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.schemas_customer.order.order import (
    CreateOrderRequest,
    CancelOrderRequest,
    ConfirmDeliveryRequest,
    OrderSuccess,
    OrderListSuccess,
    OrderTrackingSuccess,
    OrderResponse,
    OrderListResponse,
    OrderTrackingResponse,
    OrderItemResponse,
    OrderStatusHistoryItem,
)
from sqlalchemy.orm import Session
from models.user import Users
from models.order import Orders
from models.product import Products
from models.cart import Carts
from models.address import Addresses
from core.dependencies import get_current_active_user
from database import get_db
import uuid
import json
from datetime import datetime
from typing import Optional

router = APIRouter()


@router.post("/create", response_model=OrderSuccess)
async def create_order(
    data: CreateOrderRequest,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Create order from cart"""
    # Get cart
    cart = db.query(Carts).filter(Carts.user_id == current_user.id).first()
    if not cart or not cart.items:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Cart is empty"
        )

    cart_items = json.loads(cart.items)
    if not cart_items:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Cart is empty"
        )

    # Get address
    address = (
        db.query(Addresses)
        .filter(Addresses.id == data.address_id, Addresses.user_id == current_user.id)
        .first()
    )

    if not address:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Address not found"
        )

    # Calculate totals
    subtotal = 0
    order_items = []

    for item in cart_items:
        product = db.query(Products).filter(
            Products.id == item["product_id"]).first()
        if not product:
            continue

        if product.quantity < item["quantity"]:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Insufficient stock for {product.name}",
            )

        item_subtotal = float(product.price) * item["quantity"]
        subtotal += item_subtotal

        order_items.append(
            {
                "product_id": product.id,
                "product_name": product.name,
                "quantity": item["quantity"],
                "price": float(product.price),
                "subtotal": item_subtotal,
            }
        )

        # Reduce stock
        product.quantity -= item["quantity"]

    # Calculate final amounts
    discount_amount = 0  # TODO: Apply coupon
    tax_amount = subtotal * 0.15  # 15% tax
    shipping_cost = 50.0  # Fixed shipping
    total_amount = subtotal - discount_amount + tax_amount + shipping_cost

    # Create order
    order = Orders(
        id=str(uuid.uuid4()),
        order_number=f"ORD-{datetime.now().strftime('%Y%m%d')}-{str(uuid.uuid4())[:8].upper()}",
        customer_id=current_user.id,
        status="pending",
        payment_method=data.payment_method,
        payment_status="pending",
        items=json.dumps(order_items),
        subtotal=subtotal,
        discount_amount=discount_amount,
        tax_amount=tax_amount,
        shipping_cost=shipping_cost,
        total_amount=total_amount,
        shipping_address=json.dumps(address.__dict__, default=str),
        coupon_code=data.coupon_code,
        customer_notes=data.customer_notes,
    )

    db.add(order)

    # Clear cart
    cart.items = json.dumps([])

    db.commit()
    db.refresh(order)

    # TODO: Send order confirmation notification

    return OrderSuccess(
        message="Order created successfully",
        data=OrderResponse(
            id=order.id,
            order_number=order.order_number,
            customer_id=order.customer_id,
            seller_id=order.seller_id,
            delivery_agent_id=order.delivery_agent_id,
            status=order.status,
            payment_method=order.payment_method,
            payment_status=order.payment_status,
            items=[OrderItemResponse(**item)
                   for item in json.loads(order.items)],
            subtotal=order.subtotal,
            discount_amount=order.discount_amount,
            tax_amount=order.tax_amount,
            shipping_cost=order.shipping_cost,
            total_amount=order.total_amount,
            shipping_address=json.loads(order.shipping_address),
            coupon_code=order.coupon_code,
            coupon_discount=order.discount_amount,
            customer_notes=order.customer_notes,
            created_at=order.created_at,
        ),
    )


@router.get("/list", response_model=OrderListSuccess)
async def list_orders(
    page: int = 1,
    limit: int = 10,
    search: Optional[str] = None,
    status: Optional[str] = None,
    sort_by: Optional[str] = "created_at",
    sort_order: Optional[str] = "desc",
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """List user's orders"""
    orders = (
        db.query(Orders)
        .filter(Orders.customer_id == current_user.id)
        .order_by(getattr(Orders, sort_by).desc() if sort_order == "desc" else getattr(Orders, sort_by).asc())
        .all()
    )

    total = len(orders)
    orders = orders[(page - 1) * limit:page * limit]
    orders = sorted(orders, key=lambda x: getattr(
        x, sort_by), reverse=sort_order == "desc")
    if search:
        orders = [order for order in orders if search.lower()
                  in order.order_number.lower()]
    if status:
        orders = [order for order in orders if order.status == status]
    orders_response = []
    for order in orders:
        orders_response.append(
            OrderResponse(
                id=order.id,
                order_number=order.order_number,
                customer_id=order.customer_id,
                seller_id=order.seller_id,
                delivery_agent_id=order.delivery_agent_id,
                status=order.status,
                payment_method=order.payment_method,
                payment_status=order.payment_status,
                items=[OrderItemResponse(**item)
                       for item in json.loads(order.items)],
                subtotal=order.subtotal,
                discount_amount=order.discount_amount,
                tax_amount=order.tax_amount,
                shipping_cost=order.shipping_cost,
                total_amount=order.total_amount,
                shipping_address=json.loads(order.shipping_address),
                coupon_code=order.coupon_code,
                coupon_discount=order.discount_amount,
                customer_notes=order.customer_notes,
                created_at=order.created_at,
                updated_at=order.updated_at,
            )
        )

    return OrderListSuccess(
        message="Orders retrieved successfully",
        data=OrderListResponse(orders=orders_response,
                               total=len(orders_response)),
    )


@router.get("/details/{order_id}", response_model=OrderSuccess)
async def get_order(
    order_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Get order details"""
    order = (
        db.query(Orders)
        .filter(Orders.id == order_id, Orders.customer_id == current_user.id)
        .first()
    )

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Order not found"
        )

    return OrderSuccess(
        message="Order retrieved successfully",
        data=OrderResponse(
            id=order.id,
            order_number=order.order_number,
            customer_id=order.customer_id,
            seller_id=order.seller_id,
            delivery_agent_id=order.delivery_agent_id,
            status=order.status,
            payment_method=order.payment_method,
            payment_status=order.payment_status,
            items=[OrderItemResponse(**item)
                   for item in json.loads(order.items)],
            subtotal=order.subtotal,
            discount_amount=order.discount_amount,
            tax_amount=order.tax_amount,
            shipping_cost=order.shipping_cost,
            total_amount=order.total_amount,
            shipping_address=json.loads(order.shipping_address),
            tracking_number=order.tracking_number,
            tracking_url=order.tracking_url,
            coupon_code=order.coupon_code,
            coupon_discount=order.discount_amount,
            customer_notes=order.customer_notes,
            created_at=order.created_at,
            updated_at=order.updated_at,
            confirmed_at=order.confirmed_at,
            shipped_at=order.shipped_at,
            cancelled_at=order.cancelled_at,
        ),
    )


@router.post("/cancel/{order_id}", response_model=OrderSuccess)
async def cancel_order(
    order_id: str,
    data: CancelOrderRequest,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Cancel order"""
    order = (
        db.query(Orders)
        .filter(Orders.id == order_id, Orders.customer_id == current_user.id)
        .first()
    )

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Order not found"
        )

    if order.status not in ["pending", "confirmed"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Order cannot be cancelled"
        )

    order.status = "cancelled"
    order.cancelled_at = datetime.utcnow()
    order.cancellation_reason = data.reason

    # Restore stock
    items = json.loads(order.items)
    for item in items:
        product = db.query(Products).filter(
            Products.id == item["product_id"]).first()
        if product:
            product.stock += item["quantity"]

    db.commit()
    db.refresh(order)

    return await get_order(order_id, current_user, db)


@router.get("/track/{order_id}", response_model=OrderTrackingSuccess)
async def track_order(
    order_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Track order status"""
    order = (
        db.query(Orders)
        .filter(Orders.id == order_id, Orders.customer_id == current_user.id)
        .first()
    )

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Order not found"
        )

    # Build status history
    history = []
    if order.created_at:
        history.append(
            OrderStatusHistoryItem(
                status="pending", notes="Order placed", created_at=order.created_at
            )
        )
    if order.confirmed_at:
        history.append(
            OrderStatusHistoryItem(
                status="confirmed",
                notes="Order confirmed",
                created_at=order.confirmed_at,
            )
        )
    if order.shipped_at:
        history.append(
            OrderStatusHistoryItem(
                status="shipped", notes="Order shipped", created_at=order.shipped_at
            )
        )
    if order.cancelled_at:
        history.append(
            OrderStatusHistoryItem(
                status="cancelled",
                notes=order.cancellation_reason or "Order cancelled",
                created_at=order.cancelled_at,
            )
        )

    return OrderTrackingSuccess(
        message="Order tracking retrieved successfully",
        data=OrderTrackingResponse(
            order_number=order.order_number,
            current_status=order.status,
            history=history,
            estimated_delivery=order.estimated_delivery_date,
        ),
    )


@router.post("confirm-delivery/{order_id}", response_model=OrderSuccess)
async def confirm_delivery(
    order_id: str,
    data: ConfirmDeliveryRequest,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Confirm delivery with OTP"""
    order = (
        db.query(Orders)
        .filter(Orders.id == order_id, Orders.customer_id == current_user.id)
        .first()
    )

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Order not found"
        )

    if order.status != "out_for_delivery":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Order is not out for delivery",
        )

    # TODO: Verify OTP code
    if data.otp_code != order.delivery_otp:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Invalid OTP code"
        )

    order.status = "delivered"
    order.delivered_at = datetime.utcnow()
    order.payment_status = "completed"

    db.commit()
    db.refresh(order)

    return await get_order(order_id, current_user, db)
