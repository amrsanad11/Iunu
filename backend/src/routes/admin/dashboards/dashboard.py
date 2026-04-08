"""Admin Dashboard Routes - Retrieve admin statistics and analytics"""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import func, select

from models.postgresql.users import Users
from models.postgresql.products import Products
from models.postgresql.orders import Orders
from core.dependencies import require_role
from databases_connection.postgres_db import get_db

router = APIRouter()

 
@router.get("/admin")
async def admin_dashboard(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get admin dashboard statistics"""
    # User statistics
    total_users = (await db.execute(select(func.count(Users.id)))).scalar() or 0
    total_customers = (
        await db.execute(select(func.count(Users.id)).filter(Users.role == "customer"))
    ).scalar() or 0

    # Product statistics
    total_products = (await db.execute(select(func.count(Products.id)))).scalar() or 0
    active_products = (
        await db.execute(
            select(func.count(Products.id)).filter(Products.status == "active")
        )
    ).scalar() or 0

    # Order statistics
    total_orders = (await db.execute(select(func.count(Orders.id)))).scalar() or 0
    pending_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "pending")
        )
    ).scalar() or 0
    completed_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "delivered")
        )
    ).scalar() or 0

    cancelled_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "cancelled")
        )
    ).scalar() or 0
    refunded_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "refunded")
        )
    ).scalar() or 0
    confirmed_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "confirmed")
        )
    ).scalar() or 0
    processing_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "processing")
        )
    ).scalar() or 0
    shipped_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "shipped")
        )
    ).scalar() or 0
    out_for_delivery_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "out_for_delivery")
        )
    ).scalar() or 0

    # Revenue statistics
    total_revenue = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.payment_status == "pending"
            )
        )
    ).scalar() or 0

    return {
        "status": "success",
        "data": {
            "users": {
                "total": total_users,
                "customers": total_customers,
            },
            "products": {"total": total_products, "active": active_products},
            "orders": {
                "total": total_orders,
                "pending": pending_orders,
                "completed": completed_orders,
                "cancelled": cancelled_orders,
                "refunded": refunded_orders,
                "confirmed": confirmed_orders,
                "processing": processing_orders,
                "shipped": shipped_orders,
                "out_for_delivery": out_for_delivery_orders,
            },
            "revenue": {"total": float(total_revenue), "currency": "SAR"},
        },
    }


@router.get("/delivery")
async def delivery_dashboard(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get delivery agent dashboard statistics"""
    total_deliveries = (
        await db.execute(
            select(func.count(Orders.id)).filter(
                Orders.delivery_agent_id == current_user.id,
                Orders.status == "delivered",
            )
        )
    ).scalar() or 0

    # Active deliveries
    active_deliveries = (
        await db.execute(
            select(func.count(Orders.id)).filter(
                Orders.delivery_agent_id == current_user.id,
                Orders.status == "out_for_delivery",
            )
        )
    ).scalar() or 0

    # Calculate total earnings from deliveries
    total_earnings = total_deliveries * 30  # Standard delivery fee per order

    # Available orders for delivery
    available_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(
                Orders.status == "shipped", Orders.delivery_agent_id == None
            )
        )
    ).scalar() or 0

    return {
        "status": "success",
        "message": "Dashboard data retrieved",
        "data": {
            "total_deliveries": total_deliveries,
            "active_deliveries": active_deliveries,
            "available_orders": available_orders,
            "total_earnings": total_earnings,
            "currency": "SAR",
        },
    }


@router.get("/global")
async def hq_global_dashboard(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get global HQ dashboard statistics"""
    # pylint: disable=not-callable

    # Store statistics
    total_stores = (
        await db.execute(select(func.count(Users.id)).filter(Users.role == "seller"))
    ).scalar() or 0

    active_stores = (
        await db.execute(
            select(func.count(Users.id)).filter(
                Users.role == "seller", Users.is_active == True
            )
        )
    ).scalar() or 0

    # Global user statistics
    total_customers = (
        await db.execute(select(func.count(Users.id)).filter(Users.role == "customer"))
    ).scalar() or 0

    total_delivery_agents = (
        await db.execute(select(func.count(Users.id)).filter(Users.role == "delivery"))
    ).scalar() or 0

    # Global product statistics
    total_products = (await db.execute(select(func.count(Products.id)))).scalar() or 0
    active_products = (
        await db.execute(
            select(func.count(Products.id)).filter(Products.status == "active")
        )
    ).scalar() or 0

    # Global order statistics
    total_orders = (await db.execute(select(func.count(Orders.id)))).scalar() or 0
    pending_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "pending")
        )
    ).scalar() or 0
    completed_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(Orders.status == "delivered")
        )
    ).scalar() or 0

    # Global revenue
    total_revenue = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.payment_status == "completed"
            )
        )
    ).scalar() or 0

    # Platform commission (15%)
    platform_commission = float(total_revenue) * 0.15

    return {
        "status": "success",
        "data": {
            "stores": {
                "total": total_stores,
                "active": active_stores,
                "inactive": total_stores - active_stores,
            },
            "users": {
                "customers": total_customers,
                "delivery_agents": total_delivery_agents,
                "total": total_customers + total_delivery_agents + total_stores,
            },
            "products": {"total": total_products, "active": active_products},
            "orders": {
                "total": total_orders,
                "pending": pending_orders,
                "completed": completed_orders,
            },
            "revenue": {
                "total": float(total_revenue),
                "platform_commission": platform_commission,
                "currency": "EGP",
            },
        },
    }


@router.get("/analytics/revenue")
async def revenue_analytics(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get revenue analytics"""
    # pylint: disable=not-callable
    total_revenue = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.payment_status == "pending"
            )
        )
    ).scalar() or 0

    return {
        "status": "success",
        "data": {
            "total_revenue": float(total_revenue),
            "platform_commission": float(total_revenue) * 0.15,
            "seller_earnings": float(total_revenue) * 0.85,
            "currency": "EGP",
        },
    }


@router.get("/analytics/growth")
async def growth_analytics(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get growth analytics"""
    # pylint: disable=not-callable
    total_users = (await db.execute(select(func.count(Users.id)))).scalar() or 0
    total_orders = (await db.execute(select(func.count(Orders.id)))).scalar() or 0

    return {
        "status": "success",
        "data": {
            "total_users": total_users,
            "total_orders": total_orders,
            "growth_rate": "N/A",  # TODO: Calculate actual growth
        },
    }


@router.get("/analytics/top-stores")
async def top_stores_analytics(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get top performing stores"""
    # Get sellers with their revenue
    result = await db.execute(select(Users).filter(Users.role == "seller"))
    sellers = result.scalars().all()

    stores_revenue = []
    for seller in sellers:
        # pylint: disable=not-callable
        revenue = (
            await db.execute(
                select(func.sum(Orders.total_amount)).filter(
                    Orders.seller_id == seller.id, Orders.payment_status == "completed"
                )
            )
        ).scalar() or 0

        stores_revenue.append(
            {
                "store_id": seller.id,
                "store_name": seller.full_name,
                "revenue": float(revenue),
            }
        )

    # Sort by revenue
    stores_revenue.sort(key=lambda x: x["revenue"], reverse=True)

    # Top 10
    return {"status": "success", "data": {"top_stores": stores_revenue[:10]}}
