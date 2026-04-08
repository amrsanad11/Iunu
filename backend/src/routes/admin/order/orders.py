"""Admin Order Routes - Handle order management"""

from typing import Optional
import json
from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, Query, Body
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func, or_

from models.postgresql.users import Users
from models.postgresql.orders import Orders
from models.postgresql.products import Products
from core.dependencies import require_role
from databases_connection.postgres_db import get_db
from schemas.admin.schemas_seller.order.order_schemas import (
    OrderFilterRequest,
    ConfirmOrderRequest,
    ShipOrderRequest,
    CancelOrderRequest,
    OrderListResponse,
    OrderDetailResponse,
    OrderStatusResponse,
    OrderStatsResponse,
)


router = APIRouter()


@router.get('/list')
async def list_all_orders(
    status_filter: Optional[str] = None,
    customer_id: Optional[str] = None,
    seller_id: Optional[str] = None,
    delivery_agent_id: Optional[str] = None,
    payment_status: Optional[str] = None,
    payment_method: Optional[str] = None,
    order_number: Optional[str] = None,
    created_at: Optional[str] = None,
    updated_at: Optional[str] = None,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db)
):
    """List all orders"""
    query = select(Orders)
    if status_filter:
        query = query.filter(Orders.status == status_filter)
    if customer_id:
        query = query.filter(Orders.customer_id == customer_id)
    if seller_id:
        query = query.filter(Orders.seller_id == seller_id)
    if delivery_agent_id:
        query = query.filter(Orders.delivery_agent_id == delivery_agent_id)
    if payment_status:
        query = query.filter(Orders.payment_status == payment_status)
    if payment_method:
        query = query.filter(Orders.payment_method == payment_method)
    if order_number:
        query = query.filter(Orders.order_number == order_number)
    if created_at:
        query = query.filter(Orders.created_at == created_at)
    if updated_at:
        query = query.filter(Orders.updated_at == updated_at)

    result = await db.execute(query.order_by(Orders.created_at.desc()))
    orders = result.scalars().all()

    return {
        "status": "success",
        "data": {
            "orders": [
                {
                    "id": o.id,
                    "order_number": o.order_number,
                    "customer_id": o.customer_id,
                    "seller_id": o.seller_id,
                    "status": o.status,
                    "payment_status": o.payment_status,
                    "total_amount": o.total_amount,
                    "created_at": o.created_at,
                    "updated_at": o.updated_at,
                    "items": json.loads(o.items) if o.items else [],
                    "payment_method": o.payment_method,
                    "delivery_agent_id": o.delivery_agent_id,
                    "cancelled_at": o.cancelled_at,
                    "shipped_at": o.shipped_at,
                    "confirmed_at": o.confirmed_at,
                    "delivered_at": o.delivered_at,
                    "estimated_delivery_date": o.estimated_delivery_date,
                    "delivery_otp": o.delivery_otp,
                    "delivery_proof": o.delivery_proof,
                    "tracking_number": o.tracking_number,
                    "tracking_url": o.tracking_url,
                    "payment_transaction_id": o.payment_transaction_id,
                    "payment_details": o.payment_details,
                    "customer_notes": o.customer_notes,
                    "admin_notes": o.admin_notes,
                    "metadata_": o.metadata_,
                } for o in orders
            ],
            "total": len(orders)
        }
    }


@router.get('/details/{order_id}')
async def get_order_details(
    order_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db)
):
    """Get order details by ID"""
    result = await db.execute(select(Orders).filter(Orders.id == order_id))
    order = result.scalar_one_or_none()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    return {
        "status": "success",
        "data": {
            "id": order.id,
            "order_number": order.order_number,
            "customer_id": order.customer_id,
            "seller_id": order.seller_id,
            "delivery_agent_id": order.delivery_agent_id,
            "status": order.status,
            "payment_method": order.payment_method,
            "payment_status": order.payment_status,
            "items": json.loads(order.items) if order.items else [],
            "total_amount": order.total_amount,
            "created_at": order.created_at,
            "updated_at": order.updated_at,
            "confirmed_at": order.confirmed_at,
            "shipped_at": order.shipped_at,
            "cancelled_at": order.cancelled_at,
            "delivered_at": order.delivered_at,
            "estimated_delivery_date": order.estimated_delivery_date,
            "delivery_otp": order.delivery_otp,
            "delivery_proof": order.delivery_proof,
            "tracking_number": order.tracking_number,
            "tracking_url": order.tracking_url,
            "payment_transaction_id": order.payment_transaction_id,
            "payment_details": order.payment_details,
            "customer_notes": order.customer_notes,
            "admin_notes": order.admin_notes,
            "metadata_": order.metadata_,
        }
    }


@router.put('/status/{order_id}')
async def update_order_status(
    order_id: str,
    new_status: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db)
):
    """Update order status"""
    result = await db.execute(select(Orders).filter(Orders.id == order_id))
    order = result.scalar_one_or_none()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    order.status = new_status
    await db.commit()
    return {"status": "success", "message": "Order status updated"}


@router.delete('/delete/{order_id}')
async def delete_order(
    order_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db)
):
    """Delete order"""
    result = await db.execute(select(Orders).filter(Orders.id == order_id))
    order = result.scalar_one_or_none()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    await db.delete(order)
    await db.commit()
    return {"status": "success", "message": "Order deleted"}


@router.get("/list", response_model=OrderListResponse)
@router.get("/list", response_model=OrderListResponse)
async def list_seller_orders(
    status_filter: Optional[str] = Query(None, alias="status"),
    payment_status: Optional[str] = Query(None),
    payment_method: Optional[str] = Query(None),
    search: Optional[str] = Query(None),
    date_from: Optional[str] = Query(None),
    date_to: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    sort_by: str = Query("created_at"),
    sort_order: str = Query("desc"),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """List seller's orders with filtering and pagination"""
    query = select(Orders).filter(Orders.seller_id == current_user.id)

    # Apply filters
    if status_filter:
        query = query.filter(Orders.status == status_filter)

    if payment_status:
        query = query.filter(Orders.payment_status == payment_status)

    if payment_method:
        query = query.filter(Orders.payment_method == payment_method)

    if search:
        query = query.filter(
            or_(
                Orders.order_number.ilike(f"%{search}%"),
                Orders.customer_id.ilike(f"%{search}%"),
            )
        )

    if date_from:
        try:
            date_from_dt = datetime.fromisoformat(
                date_from.replace("Z", "+00:00"))
            query = query.filter(Orders.created_at >= date_from_dt)
        except ValueError:
            pass

    if date_to:
        try:
            date_to_dt = datetime.fromisoformat(date_to.replace("Z", "+00:00"))
            query = query.filter(Orders.created_at <= date_to_dt)
        except ValueError:
            pass

    # Get total count
    count_query = select(func.count()).select_from(query.subquery())
    total = (await db.execute(count_query)).scalar() or 0

    # Apply sorting
    if sort_by == "total_amount":
        order_col = Orders.total_amount
    elif sort_by == "status":
        order_col = Orders.status
    else:
        order_col = Orders.created_at

    if sort_order == "asc":
        query = query.order_by(order_col.asc())
    else:
        query = query.order_by(order_col.desc())

    # Apply pagination
    offset = (page - 1) * limit
    result = await db.execute(query.offset(offset).limit(limit))
    orders = result.scalars().all()

    return {
        "status": "success",
        "message": "Orders retrieved successfully",
        "data": {
            "orders": [
                {
                    "id": o.id,
                    "order_number": o.order_number,
                    "customer_id": o.customer_id,
                    "status": o.status,
                    "payment_status": o.payment_status,
                    "payment_method": o.payment_method,
                    "total_amount": float(o.total_amount),
                    "created_at": o.created_at.isoformat(),
                }
                for o in orders
            ],
            "total": total,
            "page": page,
            "limit": limit,
            "pages": (total + limit - 1) // limit,
        },
    }


@router.get("/stats", response_model=OrderStatsResponse)
async def get_order_stats(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get order statistics"""
    # pylint: disable=not-callable
    total = (
        await db.execute(
            select(func.count(Orders.id))
            .filter(Orders.seller_id == current_user.id)
        )
    ).scalar() or 0

    pending = (
        await db.execute(
            select(func.count(Orders.id))
            .filter(Orders.seller_id == current_user.id, Orders.status == "pending")
        )
    ).scalar() or 0

    confirmed = (
        await db.execute(
            select(func.count(Orders.id))
            .filter(Orders.seller_id == current_user.id, Orders.status == "confirmed")
        )
    ).scalar() or 0

    shipped = (
        await db.execute(
            select(func.count(Orders.id))
            .filter(Orders.seller_id == current_user.id, Orders.status == "shipped")
        )
    ).scalar() or 0

    delivered = (
        await db.execute(
            select(func.count(Orders.id))
            .filter(Orders.seller_id == current_user.id, Orders.status == "delivered")
        )
    ).scalar() or 0

    cancelled = (
        await db.execute(
            select(func.count(Orders.id))
            .filter(Orders.seller_id == current_user.id, Orders.status == "cancelled")
        )
    ).scalar() or 0

    total_revenue = (
        await db.execute(
            select(func.sum(Orders.total_amount))
            .filter(Orders.seller_id == current_user.id, Orders.payment_status == "paid")
        )
    ).scalar() or 0

    return {
        "status": "success",
        "message": "Order statistics retrieved",
        "data": {
            "total": total,
            "pending": pending,
            "confirmed": confirmed,
            "shipped": shipped,
            "delivered": delivered,
            "cancelled": cancelled,
            "total_revenue": float(total_revenue),
        },
    }


@router.get("/detail/{order_id}")
async def get_order_detail(
    order_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get order details with items"""
    result = await db.execute(
        select(Orders)
        .filter(Orders.id == order_id, Orders.seller_id == current_user.id)
    )
    order = result.scalar_one_or_none()

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Order not found"
        )

    # Parse items
    items = []
    try:
        items_data = (
            json.loads(order.items) if isinstance(
                order.items, str) else order.items
        )
        for item in items_data: #type: ignore
            # Get product details
            p_result = await db.execute(select(Products).filter(Products.id == item.get("product_id")))
            product = p_result.scalar_one_or_none()
            
            items.append(
                {
                    "product_id": item.get("product_id"),
                    "product_name": item.get(
                        "name", product.name if product else "Unknown"
                    ),
                    "product_image": item.get(
                        "image",
                        (
                            product.images.split(",")[0]
                            if product and product.images
                            else None
                        ),
                    ),
                    "quantity": item.get("quantity", 1),
                    "price": float(item.get("price", 0)),
                    "total": float(item.get("quantity", 1) * item.get("price", 0)),
                }
            )
    except:
        items = []

    # Parse shipping address
    shipping_address = {}
    try:
        shipping_address = (
            json.loads(order.shipping_address)
            if isinstance(order.shipping_address, str)
            else order.shipping_address
        )
    except:
        shipping_address = {}

    return {
        "status": "success",
        "message": "Order retrieved successfully",
        "data": {
            "id": order.id,
            "order_number": order.order_number,
            "customer_id": order.customer_id,
            "seller_id": order.seller_id,
            "status": order.status,
            "payment_status": order.payment_status,
            "payment_method": order.payment_method,
            "items": items,
            "subtotal": float(order.subtotal),
            "discount_amount": (
                float(order.discount_amount) if order.discount_amount else 0
            ),
            "tax_amount": float(order.tax_amount) if order.tax_amount else 0,
            "shipping_cost": float(order.shipping_cost) if order.shipping_cost else 0,
            "total_amount": float(order.total_amount),
            "coupon_code": order.coupon_code,
            "coupon_discount": (
                float(order.coupon_discount) if order.coupon_discount else 0
            ),
            "shipping_address": shipping_address,
            "billing_address": (
                json.loads(
                    order.billing_address) if order.billing_address else None
            ),
            "tracking_number": order.tracking_number,
            "tracking_url": order.tracking_url,
            "estimated_delivery_date": (
                order.estimated_delivery_date.isoformat()
                if order.estimated_delivery_date
                else None
            ),
            "customer_notes": order.customer_notes,
            "admin_notes": order.admin_notes,
            "created_at": order.created_at.isoformat(),
            "updated_at": order.updated_at.isoformat() if order.updated_at else None,
            "confirmed_at": (
                order.confirmed_at.isoformat() if order.confirmed_at else None
            ),
            "shipped_at": order.shipped_at.isoformat() if order.shipped_at else None,
            "delivered_at": (
                order.delivered_at.isoformat() if order.delivered_at else None
            ),
            "cancelled_at": (
                order.cancelled_at.isoformat() if order.cancelled_at else None
            ),
        },
    }


@router.post("/confirm/{order_id}", response_model=OrderStatusResponse)
async def confirm_order(
    order_id: str,
    request: Optional[ConfirmOrderRequest] = Body(None),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Confirm order"""
    result = await db.execute(
        select(Orders)
        .filter(Orders.id == order_id, Orders.seller_id == current_user.id)
    )
    order = result.scalar_one_or_none()

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Order not found"
        )

    if order.status != "pending":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Order cannot be confirmed"
        )

    order.status = "confirmed"
    order.confirmed_at = datetime.utcnow()

    if request:
        if request.estimated_delivery_date:
            order.estimated_delivery_date = request.estimated_delivery_date
        if request.admin_notes:
            order.admin_notes = request.admin_notes

    await db.commit()

    return {"status": "success", "message": "Order confirmed"}


@router.post("/ship/{order_id}", response_model=OrderStatusResponse)
async def ship_order(
    order_id: str,
    request: ShipOrderRequest,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Mark order as shipped"""
    result = await db.execute(
        select(Orders)
        .filter(Orders.id == order_id, Orders.seller_id == current_user.id)
    )
    order = result.scalar_one_or_none()

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Order not found"
        )

    if order.status != "confirmed":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Order must be confirmed first",
        )

    order.status = "shipped"
    order.shipped_at = datetime.utcnow()
    order.tracking_number = request.tracking_number

    if request.tracking_url:
        order.tracking_url = request.tracking_url
    if request.estimated_delivery_date:
        order.estimated_delivery_date = request.estimated_delivery_date

    await db.commit()

    return {"status": "success", "message": "Order shipped"}


@router.post("/cancel/{order_id}", response_model=OrderStatusResponse)
async def cancel_order(
    order_id: str,
    request: CancelOrderRequest,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Cancel order"""
    result = await db.execute(
        select(Orders)
        .filter(Orders.id == order_id, Orders.seller_id == current_user.id)
    )
    order = result.scalar_one_or_none()

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Order not found"
        )

    if order.status in ["delivered", "cancelled", "refunded"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Order cannot be cancelled"
        )

    order.status = "cancelled"
    order.cancelled_at = datetime.utcnow()

    # Add cancellation reason to admin notes
    cancellation_note = f"Cancelled by seller: {request.reason}"
    if order.admin_notes:
        order.admin_notes = f"{order.admin_notes}\n{cancellation_note}"
    else:
        order.admin_notes = cancellation_note

    # Handle refund if requested
    if request.refund and order.payment_status == "paid":
        order.payment_status = "refunded"
        order.status = "refunded"

    await db.commit()

    return {
        "status": "success",
        "message": "Order cancelled successfully",
        "data": {"refund_initiated": request.refund},
    }



