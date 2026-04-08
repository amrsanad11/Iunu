# apps/plaza_customer/order/orders.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.order.order import (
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
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from models.postgresql.orders import Orders
from models.postgresql.products import Products
from models.postgresql.carts import Carts
from models.postgresql.addresses import Addresses
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db
import uuid
import json
from datetime import datetime
from typing import Optional



def parse_json_field(field):
    if isinstance(field, str):
        try:
            return json.loads(field)
        except Exception:
            return None
    return field


def parse_items(items):
    data = parse_json_field(items)

    if not data:
        return []

    # لو dict واحد → نحوله list
    if isinstance(data, dict):
        data = [data]

    # نتأكد إنه list
    if not isinstance(data, list):
        return []

    # نرجع بس العناصر اللي dict
    return [item for item in data if isinstance(item, dict)]

# def parse_json_field(field):
#     if isinstance(field, str):
#         try:
#             return json.loads(field)
#         except Exception:
#             return None
#     return field


# def parse_items(items):
#     data = parse_json_field(items)

#     if not data or not isinstance(data, list):
#         return []

#     return data


router = APIRouter()


@router.post("/create", response_model=OrderSuccess)
async def create_order(
    data: CreateOrderRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Create order from cart"""
    # Get cart
    result = await db.execute(select(Carts).filter(Carts.user_id == current_user.id))
    cart = result.scalar_one_or_none()
    if not cart or not cart.items:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Cart is empty"
        )

    cart_items = (
        cart.items if not isinstance(cart.items, str) else json.loads(cart.items)
    )
    if not cart_items:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Cart is empty"
        )

    # Get address
    result = await db.execute(
        select(Addresses).filter(
            Addresses.id == data.address_id, Addresses.user_id == current_user.id
        )
    )
    address = result.scalar_one_or_none()

    if not address:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Address not found"
        )

    # Calculate totals
    subtotal = 0
    order_items = []

    for item in cart_items:
        result = await db.execute(
            select(Products).filter(Products.id == item["product_id"])
        )
        product = result.scalar_one_or_none()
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
        id=uuid.uuid4(),
        order_number=f"ORD-{datetime.now().strftime('%Y%m%d')}-{str(uuid.uuid4())[:8].upper()}",
        customer_id=current_user.id,
        status="pending",
        payment_method=data.payment_method,
        payment_status="pending",
        items=json.loads(json.dumps(order_items, default=str)),
        # items=json.dumps([item.dict() for item in order_items]),
        subtotal=subtotal,
        discount_amount=discount_amount,
        tax_amount=tax_amount,
        shipping_cost=shipping_cost,
        total_amount=total_amount,
        shipping_address=json.loads(
            json.dumps(
                {k: v for k, v in address.__dict__.items() if not k.startswith("_")},
                default=str,
            )
        ),
        coupon_code=data.coupon_code,
        customer_notes=data.customer_notes,
    )

    db.add(order)

    # Clear cart
    cart.items = json.dumps([])

    await db.commit()
    await db.refresh(order)

    # TODO: Send order confirmation notification

    return OrderSuccess(
        message="Order created successfully",
        data=OrderResponse(
            id=order.id,  # type: ignore
            order_number=order.order_number,
            customer_id=order.customer_id,  # type: ignore
            seller_id=order.seller_id,  # type: ignore
            delivery_agent_id=order.delivery_agent_id,  # type: ignore
            status=order.status,
            payment_method=order.payment_method,
            payment_status=order.payment_status,  # type: ignore
            items=[
                OrderItemResponse(**item)
                for item in (
                    order.items
                    if not isinstance(order.items, str)
                    else json.loads(order.items)
                )
            ],
            subtotal=order.subtotal,
            discount_amount=order.discount_amount,  # type: ignore
            tax_amount=order.tax_amount,  # type: ignore
            shipping_cost=order.shipping_cost,  # type: ignore
            total_amount=order.total_amount,
            shipping_address=(
                order.shipping_address
                if not isinstance(order.shipping_address, str)
                else json.loads(order.shipping_address)
            ),
            coupon_code=order.coupon_code,
            coupon_discount=order.discount_amount,  # type: ignore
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
    db: AsyncSession = Depends(get_db),
):
    """List user's orders"""

    # ✅ حماية من sort_by الغلط (مهم جدًا)
    if not hasattr(Orders, sort_by): # type: ignore
        sort_by = "created_at"

    order_column = getattr(Orders, sort_by)# type: ignore

    result = await db.execute(
        select(Orders)
        .filter(Orders.customer_id == current_user.id)
        .order_by(order_column.desc() if sort_order == "desc" else order_column.asc())
    )

    orders = result.scalars().all()

    # 🔍 filtering
    if search:
        orders = [
            order
            for order in orders
            if search.lower() in (order.order_number or "").lower()
        ]

    if status:
        orders = [order for order in orders if order.status == status]

    total = len(orders)

    # 📄 pagination
    orders = orders[(page - 1) * limit : page * limit]

    orders_response = []

    for order in orders:
        parsed_items = parse_items(order.items)

        items_response = [
            OrderItemResponse(**item) for item in parsed_items if isinstance(item, dict)
        ]

        shipping_address = parse_json_field(order.shipping_address) or {}

        orders_response.append(
            OrderResponse(
                id=order.id,  # type: ignore
                order_number=order.order_number,
                customer_id=order.customer_id,# type: ignore
                seller_id=order.seller_id,# type: ignore
                delivery_agent_id=order.delivery_agent_id,# type: ignore
                status=order.status,
                payment_method=order.payment_method,
                payment_status=order.payment_status,# type: ignore
                items=items_response,
                subtotal=order.subtotal,
                discount_amount=order.discount_amount,# type: ignore
                tax_amount=order.tax_amount,# type: ignore
                shipping_cost=order.shipping_cost,# type: ignore
                total_amount=order.total_amount,# type: ignore
                shipping_address=shipping_address,
                coupon_code=order.coupon_code,
                coupon_discount=order.discount_amount,# type: ignore
                customer_notes=order.customer_notes,
                created_at=order.created_at,
                updated_at=order.updated_at,
            )
        )

    return OrderListSuccess(
        message="Orders retrieved successfully",
        data=OrderListResponse(
            orders=orders_response,
            total=total,  # ✅ مهم ترجع total الحقيقي مش بعد pagination
        ),
    )


# @router.get("/list", response_model=OrderListSuccess)
# async def list_orders(
#     page: int = 1,
#     limit: int = 10,
#     search: Optional[str] = None,
#     status: Optional[str] = None,
#     sort_by: Optional[str] = "created_at",
#     sort_order: Optional[str] = "desc",
#     current_user: Users = Depends(get_current_active_user),
#     db: AsyncSession = Depends(get_db),
# ):
#     """List user's orders"""
#     result = await db.execute(
#         select(Orders)
#         .filter(Orders.customer_id == current_user.id)
#         .order_by(getattr(Orders, sort_by).desc() if sort_order == "desc" else getattr(Orders, sort_by).asc()) #type: ignore
#     )
#     orders = result.scalars().all()

#     if search:
#         orders = [order for order in orders if search.lower()
#                   in order.order_number.lower()]
#     if status:
#         orders = [order for order in orders if order.status == status]

#     orders = sorted(orders, key=lambda x: getattr(
#         x, sort_by), reverse=sort_order == "desc") #type: ignore
#     total = len(orders)
#     orders = orders[(page - 1) * limit:page * limit]
#     orders_response = []
#     for order in orders:
#         orders_response.append(
#             OrderResponse(
#                 id=order.id, #type: ignore
#                 order_number=order.order_number,
#                 customer_id=order.customer_id,#type: ignore
#                 seller_id=order.seller_id,#type: ignore
#                 delivery_agent_id=order.delivery_agent_id,#type: ignore
#                 status=order.status,
#                 payment_method=order.payment_method,
#                 payment_status=order.payment_status,#type: ignore
#                 items=[OrderItemResponse(**item)
#                        for item in (order.items if not isinstance(order.items, str) else json.loads(order.items))],
#                 subtotal=order.subtotal,
#                 discount_amount=order.discount_amount,#type: ignore
#                 tax_amount=order.tax_amount,#type: ignore
#                 shipping_cost=order.shipping_cost,#type: ignore
#                 total_amount=order.total_amount,
#                 shipping_address=order.shipping_address if not isinstance(order.shipping_address, str) else json.loads(order.shipping_address),
#                 coupon_code=order.coupon_code,
#                 coupon_discount=order.discount_amount,#type: ignore
#                 customer_notes=order.customer_notes,
#                 created_at=order.created_at,
#                 updated_at=order.updated_at,
#             )
#         )

#     return OrderListSuccess(
#         message="Orders retrieved successfully",
#         data=OrderListResponse(orders=orders_response,
#                                total=len(orders_response)),
#     )

def safe_parse_json(field):
    if isinstance(field, str):
        try:
            return json.loads(field)
        except Exception:
            return None
    return field


def safe_parse_items(items):
    data = safe_parse_json(items)

    if not data:
        return []

    # لو dict واحد → نحوله list
    if isinstance(data, dict):
        data = [data]

    # لازم يبقى list
    if not isinstance(data, list):
        return []

    # نرجع dict بس
    return [item for item in data if isinstance(item, dict)]


@router.get("/details/{order_id}", response_model=OrderSuccess)
async def get_order(
    order_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Get order details"""

    result = await db.execute(
        select(Orders).filter(
            Orders.id == order_id,
            Orders.customer_id == current_user.id,
        )
    )
    order = result.scalar_one_or_none()

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Order not found",
        )

    # ✅ حل المشكلة هنا
    parsed_items = safe_parse_items(order.items)

    items_response = [
        OrderItemResponse(**item)
        for item in parsed_items
    ]

    shipping_address = safe_parse_json(order.shipping_address) or {}

    return OrderSuccess(
        message="Order retrieved successfully",
        data=OrderResponse(
            id=order.id,#type: ignore
            order_number=order.order_number,
            customer_id=order.customer_id,#type: ignore
            seller_id=order.seller_id,#type: ignore
            delivery_agent_id=order.delivery_agent_id,#type: ignore
            status=order.status,
            payment_method=order.payment_method,
            payment_status=order.payment_status,#type: ignore
            items=items_response,
            subtotal=order.subtotal,
            discount_amount=order.discount_amount,#type: ignore
            tax_amount=order.tax_amount,#type: ignore
            shipping_cost=order.shipping_cost,#type: ignore
            total_amount=order.total_amount,
            shipping_address=shipping_address,
            tracking_number=order.tracking_number,
            tracking_url=order.tracking_url,
            coupon_code=order.coupon_code,
            coupon_discount=order.discount_amount, #type: ignore
            customer_notes=order.customer_notes,
            created_at=order.created_at,
            updated_at=order.updated_at,
            confirmed_at=order.confirmed_at,
            shipped_at=order.shipped_at,
            cancelled_at=order.cancelled_at,
        ),
    )

# @router.get("/details/{order_id}", response_model=OrderSuccess)
# async def get_order(
#     order_id: str,
#     current_user: Users = Depends(get_current_active_user),
#     db: AsyncSession = Depends(get_db),
# ):
#     """Get order details"""
#     result = await db.execute(
#         select(Orders).filter(
#             Orders.id == order_id, Orders.customer_id == current_user.id
#         )
#     )
#     order = result.scalar_one_or_none()

#     if not order:
#         raise HTTPException(
#             status_code=status.HTTP_404_NOT_FOUND, detail="Order not found"
#         )

#     return OrderSuccess(
#         message="Order retrieved successfully",
#         data=OrderResponse(
#             id=order.id,  # type: ignore
#             order_number=order.order_number,
#             customer_id=order.customer_id,  # type: ignore
#             seller_id=order.seller_id,  # type: ignore
#             delivery_agent_id=order.delivery_agent_id,  # type: ignore
#             status=order.status,
#             payment_method=order.payment_method,
#             payment_status=order.payment_status,  # type: ignore
#             items=[
#                 OrderItemResponse(**item)
#                 for item in (
#                     order.items
#                     if not isinstance(order.items, str)
#                     else json.loads(order.items)
#                 )
#             ],
#             subtotal=order.subtotal,
#             discount_amount=order.discount_amount,  # type: ignore
#             tax_amount=order.tax_amount,  # type: ignore
#             shipping_cost=order.shipping_cost,  # type: ignore
#             total_amount=order.total_amount,
#             shipping_address=(
#                 order.shipping_address
#                 if not isinstance(order.shipping_address, str)
#                 else json.loads(order.shipping_address)
#             ),
#             tracking_number=order.tracking_number,
#             tracking_url=order.tracking_url,
#             coupon_code=order.coupon_code,
#             coupon_discount=order.discount_amount,  # type: ignore
#             customer_notes=order.customer_notes,
#             created_at=order.created_at,
#             updated_at=order.updated_at,
#             confirmed_at=order.confirmed_at,
#             shipped_at=order.shipped_at,
#             cancelled_at=order.cancelled_at,
#         ),
#     )


@router.post("/cancel/{order_id}", response_model=OrderSuccess)
async def cancel_order(
    order_id: uuid.UUID,
    # data: CancelOrderRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Cancel order"""
    result = await db.execute(
        select(Orders).filter(
            Orders.id == order_id, Orders.customer_id == current_user.id
        )
    )
    order = result.scalar_one_or_none()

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
    # order.customer_notes = data.customer_notes
    # order.cancellation_reason = data.cancellation_reason

    # Restore stock
    parsed_items = safe_parse_items(order.items)

    for item in parsed_items:
        product_id = item.get("product_id")
        quantity = item.get("quantity", 0)

        if not product_id:
            continue

        result = await db.execute(
            select(Products).filter(Products.id == product_id)
        )
        product = result.scalar_one_or_none()

        if product:
            product.quantity += quantity

    await db.commit()
    await db.refresh(order)

    return await get_order(order_id, current_user, db)  # type: ignore


@router.get("/track/{order_id}", response_model=OrderTrackingSuccess)
async def track_order(
    order_id: uuid.UUID,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Track order status"""
    result = await db.execute(
        select(Orders).filter(
            Orders.id == order_id, Orders.customer_id == current_user.id
        )
    )
    order = result.scalar_one_or_none()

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
                notes=order.customer_notes or "Order cancelled",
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


@router.post("/confirm-delivery/{order_id}", response_model=OrderSuccess)
async def confirm_delivery(
    order_id: uuid.UUID,
    data: ConfirmDeliveryRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Confirm delivery with OTP"""
    result = await db.execute(
        select(Orders).filter(
            Orders.id == order_id, Orders.customer_id == current_user.id
        )
    )
    order = result.scalar_one_or_none()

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

    await db.commit()
    await db.refresh(order)

    return await get_order(order_id, current_user, db) # type: ignore
