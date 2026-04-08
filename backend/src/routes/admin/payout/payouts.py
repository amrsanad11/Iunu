"""Admin Payout Routes - Manage seller payouts and balance"""

from typing import Optional
from datetime import datetime, timedelta

from fastapi import APIRouter, Depends, status, HTTPException, Query, Body
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import func, select, desc

from models.postgresql.users import Users
from models.postgresql.orders import Orders
from core.dependencies import require_role
from databases_connection.postgres_db import get_db
from schemas.admin.schemas_seller.payout.payout_schemas import (
    PayoutRequestRequest,
    PayoutFilterRequest,
    PayoutBalanceResponse,
    PayoutHistoryResponse,
    PayoutRequestResponse,
    PayoutStatsResponse,
)

router = APIRouter()


@router.get("/balance", response_model=PayoutBalanceResponse)
async def get_system_payout_balance(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get system-wide payout balance"""
    # Calculate total earnings from completed orders
    # pylint: disable=not-callable
    total_earnings = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.payment_status.in_(["paid", "completed"]),
            )
        )
    ).scalar() or 0

    # Calculate pending earnings (confirmed but not delivered)
    pending_earnings = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.status.in_(["confirmed", "shipped", "out_for_delivery"]),
                Orders.payment_status == "pending",
            )
        )
    ).scalar() or 0

    # Calculate delivered but not yet paid
    delivered_unpaid = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.status == "delivered",
                Orders.payment_status == "pending",
            )
        )
    ).scalar() or 0

    # TODO: Subtract already paid amounts from a payouts table
    available_balance = float(total_earnings)

    # Calculate this month's earnings
    first_day_of_month = datetime.utcnow().replace(
        day=1, hour=0, minute=0, second=0, microsecond=0
    )
    monthly_earnings = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.payment_status.in_(["paid", "completed"]),
                Orders.created_at >= first_day_of_month,
            )
        )
    ).scalar() or 0

    return {
        "status": "success",
        "message": "Payout balance retrieved",
        "data": {
            "available_balance": float(available_balance),
            "pending_earnings": float(pending_earnings),
            "delivered_unpaid": float(delivered_unpaid),
            "total_earnings": float(total_earnings),
            "monthly_earnings": float(monthly_earnings),
            "currency": "SAR",
        },
    }


@router.get("/stats", response_model=PayoutStatsResponse)
async def get_system_payout_stats(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get system-wide payout statistics"""
    # pylint: disable=not-callable
    # Total completed orders
    total_orders = (
        await db.execute(
            select(func.count(Orders.id)).filter(
                Orders.payment_status.in_(["paid", "completed"]),
            )
        )
    ).scalar()

    # Average order value
    avg_order_value = (
        await db.execute(
            select(func.avg(Orders.total_amount)).filter(
                Orders.payment_status.in_(["paid", "completed"]),
            )
        )
    ).scalar() or 0

    # This week's earnings
    week_ago = datetime.utcnow() - timedelta(days=7)
    weekly_earnings = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.payment_status.in_(["paid", "completed"]),
                Orders.created_at >= week_ago,
            )
        )
    ).scalar() or 0

    # Last 30 days earnings
    month_ago = datetime.utcnow() - timedelta(days=30)
    last_30_days = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.payment_status.in_(["paid", "completed"]),
                Orders.created_at >= month_ago,
            )
        )
    ).scalar() or 0

    return {
        "status": "success",
        "message": "Payout statistics retrieved",
        "data": {
            "total_orders": total_orders,
            "average_order_value": float(avg_order_value),
            "weekly_earnings": float(weekly_earnings),
            "last_30_days": float(last_30_days),
            "currency": "SAR",
        },
    }


@router.get("/history", response_model=PayoutHistoryResponse)
async def get_payout_history(
    status_filter: Optional[str] = Query(None, alias="status"),
    date_from: Optional[str] = Query(None),
    date_to: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get system-wide payout history"""
    # TODO: Implement actual payout tracking table
    # For now, return completed orders as payout history
    query = select(Orders).filter(
        Orders.payment_status.in_(["paid", "completed"]),
    )

    # Apply filters
    if date_from:
        try:
            date_from_dt = datetime.fromisoformat(date_from.replace("Z", "+00:00"))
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

    # Apply pagination
    offset = (page - 1) * limit
    result = await db.execute(
        query.order_by(desc(Orders.delivered_at)).offset(offset).limit(limit)
    )
    completed_orders = result.scalars().all()

    payouts = []
    for order in completed_orders:
        if order.delivered_at:
            payouts.append(
                {
                    "id": order.id,
                    "order_number": order.order_number,
                    "amount": float(order.total_amount),
                    "status": "completed",
                    "payout_date": order.delivered_at.isoformat(),
                    "created_at": order.created_at.isoformat(),
                }
            )

    return {
        "status": "success",
        "message": "Payout history retrieved",
        "data": {
            "payouts": payouts,
            "total": total,
            "page": page,
            "limit": limit,
            "pages": (total + limit - 1) // limit,
        },
    }


@router.post("/request", response_model=PayoutRequestResponse)
async def request_payout(
    request: PayoutRequestRequest,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Request system payout"""
    # Check available balance
    # pylint: disable=not-callable
    total_earnings = (
        await db.execute(
            select(func.sum(Orders.total_amount)).filter(
                Orders.payment_status.in_(["paid", "completed"]),
            )
        )
    ).scalar() or 0

    if request.amount > float(total_earnings):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Insufficient balance. Available: {float(total_earnings)} SAR",
        )

    # TODO: Create payout request in payouts table
    # For now, just return success

    return {
        "status": "success",
        "message": "Payout request submitted successfully",
        "data": {
            "amount": float(request.amount),
            "status": "pending",
            "requested_at": datetime.utcnow().isoformat(),
            "bank_name": request.bank_name,
            # Last 4 digits only
            "account_number": (
                request.account_number[-4:] if request.account_number else None
            ),
            "estimated_processing_days": 3,
        },
    }
