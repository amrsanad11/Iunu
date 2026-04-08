# apps/plaza_customer/payment/checkout.py
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from models.postgresql.orders import Orders
from core.dependencies import get_current_active_user
from core.payment.factory import PaymentFactory
from databases_connection.postgres_db import get_db
from decimal import Decimal
from typing import Literal
import json

router = APIRouter()


@router.post('/create')
async def create_payment(
    order_id: str,
    payment_method: Literal["paymob", "stripe", "tabby", "tamara", "wallet"],
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Create payment for order"""

    # Get order
    result = await db.execute(select(Orders).filter(
        Orders.id == order_id,
        Orders.customer_id == current_user.id
    ))
    order = result.scalar_one_or_none()

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Order not found"
        )

    if order.payment_status == "completed":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Order already paid"
        )

    # Prepare customer info
    customer_info = {
        "user_id": str(current_user.id),
        "email": current_user.email,
        "phone": current_user.phone,
        "name": current_user.full_name,
        "first_name": current_user.full_name.split()[0] if current_user.full_name else "Customer",
        "last_name": current_user.full_name.split()[-1] if current_user.full_name and len(current_user.full_name.split()) > 1 else "User"
    }

    # Prepare metadata
    items_data = json.loads(order.items) if order.items else []
    metadata = {
        "items": items_data,
        "shipping_address": json.loads(order.shipping_address) if order.shipping_address else {}
    }

    # Create payment
    try:
        gateway = PaymentFactory.create_gateway(payment_method, db)
        result = await gateway.create_payment(
            order_id=order.id,
            amount=Decimal(str(order.total_amount)),
            currency="SAR",
            customer_info=customer_info,
            metadata=metadata
        )

        # Update order with payment info
        order.payment_method = payment_method
        if result.get("payment_id"):
            order.payment_transaction_id = result["payment_id"]

        await db.commit()

        return {
            "status": "success",
            "message": "Payment created successfully",
            "data": result
        }

    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=str(e)
        )


@router.get('/verify/{order_id}')
async def verify_payment(
    order_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Verify payment status"""

    result = await db.execute(select(Orders).filter(
        Orders.id == order_id,
        Orders.customer_id == current_user.id
    ))
    order = result.scalar_one_or_none()

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Order not found"
        )

    if not order.payment_method or not order.payment_transaction_id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No payment found for this order"
        )

    try:
        gateway = PaymentFactory.create_gateway(order.payment_method, db)
        result = await gateway.verify_payment(order.payment_transaction_id)

        # Update order status
        if result["status"] == "success":
            order.payment_status = "completed"
            order.status = "confirmed"
        elif result["status"] == "failed":
            order.payment_status = "failed"

        await db.commit()

        return {
            "status": "success",
            "message": "Payment verified",
            "data": {
                "order_id": order.id,
                "payment_status": order.payment_status,
                "order_status": order.status,
                "amount": result["amount"],
                "gateway": order.payment_method
            }
        }

    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=str(e)
        )


@router.get('/methods')
async def get_payment_methods(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Get available payment methods"""

    # Get user's wallet balance
    from models.postgresql.wallets import Wallets
    result = await db.execute(select(Wallets).filter(
        Wallets.user_id == current_user.id
    ))
    wallet = result.scalar_one_or_none()

    wallet_balance = float(wallet.balance) if wallet else 0.0 #type: ignore

    methods = [
        {
            "id": "paymob",
            "name": "Paymob",
            "description": "Pay with credit/debit card (Egypt)",
            "icon": "credit_card",
            "available": True
        },
        {
            "id": "stripe",
            "name": "Stripe",
            "description": "International credit/debit cards",
            "icon": "credit_card",
            "available": True
        },
        {
            "id": "tabby",
            "name": "Tabby",
            "description": "Buy now, pay later (MENA)",
            "icon": "calendar",
            "available": True
        },
        {
            "id": "tamara",
            "name": "Tamara",
            "description": "Buy now, pay later (Saudi)",
            "icon": "calendar",
            "available": True
        },
        {
            "id": "wallet",
            "name": "Wallet",
            "description": f"Pay with wallet balance (SAR {wallet_balance:.2f})",
            "icon": "wallet",
            "available": wallet_balance > 0
        }
    ]

    return {
        "status": "success",
        "data": {
            "methods": methods,
            "wallet_balance": wallet_balance
        }
    }
