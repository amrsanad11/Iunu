# apps/plaza_common/webhook/payment.py
from fastapi import APIRouter, Request, HTTPException, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from databases_connection.postgres_db import get_db
from core.payment.factory import PaymentFactory
from models.postgresql.orders import Orders
from datetime import datetime
import json

router = APIRouter()


@router.post('/paymob')
async def paymob_webhook(
    request: Request,
    db: AsyncSession = Depends(get_db)
):
    """Handle Paymob webhook"""
    try:
        # Get raw body
        body = await request.body()
        payload = json.loads(body)

        # Get headers
        headers = dict(request.headers)

        # Process webhook
        gateway = PaymentFactory.create_gateway("paymob" , db)
        result = await gateway.handle_webhook(payload, headers)

        # Update order
        if result.get("order_id"):
            db_result = await db.execute(select(Orders).filter(
                Orders.id == result["order_id"]
            ))
            order = db_result.scalar_one_or_none()

            if order:
                if result["status"] == "success":
                    order.payment_status = "completed"
                    order.status = "confirmed"
                elif result["status"] == "failed":
                    order.payment_status = "failed"

                order.updated_at = datetime.utcnow()
                await db.commit()

        return {"status": "success"}

    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.post('/stripe')
async def stripe_webhook(
    request: Request,
    db: AsyncSession = Depends(get_db)
):
    """Handle Stripe webhook"""
    try:
        body = await request.body()
        headers = dict(request.headers)

        gateway = PaymentFactory.create_gateway("stripe", db)
        result = await gateway.handle_webhook(body, headers)    # type: ignore

        # Update order

        if result.get("order_id"):
            db_result = await db.execute(select(Orders).filter(
                Orders.id == result["order_id"]
            ))
            order = db_result.scalar_one_or_none()

            if order:
                if result["status"] == "success":
                    order.payment_status = "completed"
                    order.status = "confirmed"
                elif result["status"] == "failed":
                    order.payment_status = "failed"

                order.updated_at = datetime.utcnow()
                await db.commit()

        return {"status": "success"}

    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.post('/tabby')
async def tabby_webhook(
    request: Request,
    db: AsyncSession = Depends(get_db)
):
    """Handle Tabby webhook"""
    try:
        body = await request.body()
        payload = json.loads(body)
        headers = dict(request.headers)

        gateway = PaymentFactory.create_gateway("tabby", db)
        result = await gateway.handle_webhook(payload, headers)

        if result.get("order_id"):
            db_result = await db.execute(select(Orders).filter(
                Orders.id == result["order_id"]
            ))
            order = db_result.scalar_one_or_none()

            if order:
                if result["status"] == "success":
                    order.payment_status = "completed"
                    order.status = "confirmed"
                elif result["status"] == "failed":
                    order.payment_status = "failed"

                order.updated_at = datetime.utcnow()
                await db.commit()

        return {"status": "success"}

    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.post('/tamara')
async def tamara_webhook(
    request: Request,
    db: AsyncSession = Depends(get_db)
):
    """Handle Tamara webhook"""
    try:
        body = await request.body()
        payload = json.loads(body)
        headers = dict(request.headers)

        gateway = PaymentFactory.create_gateway("tamara", db)
        result = await gateway.handle_webhook(payload, headers)

        if result.get("order_id"):
            db_result = await db.execute(select(Orders).filter(
                Orders.id == result["order_id"]
            ))
            order = db_result.scalar_one_or_none()

            if order:
                if result["status"] == "success":
                    order.payment_status = "completed"
                    order.status = "confirmed"
                elif result["status"] == "failed":
                    order.payment_status = "failed"

                order.updated_at = datetime.utcnow()
                await db.commit()

        return {"status": "success"}

    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))
