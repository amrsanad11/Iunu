# apps/plaza_customer/auth/send_otp.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.auth.send_otp import SendOTPRequest, SendOTPSuccess
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from databases_connection.postgres_db import get_db
from datetime import datetime, timedelta
import random

router = APIRouter()


def generate_otp() -> str:
    """Generate 6-digit OTP"""
    return str(random.randint(100000, 999999))


@router.post('/', response_model=SendOTPSuccess)
async def send_otp(
    data: SendOTPRequest,
    db: AsyncSession = Depends(get_db)
):
    # Find user by email or phone
    user = None
    if data.email:
        result = await db.execute(select(Users).filter(Users.email == data.email))
        user = result.scalar_one_or_none()
    elif data.phone:
        result = await db.execute(select(Users).filter(Users.phone == data.phone))
        user = result.scalar_one_or_none()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )

    # Generate new OTP
    otp_code = generate_otp()
    otp_expires_at = datetime.utcnow() + timedelta(minutes=10)

    # Update user with new OTP
    user.otp_code = otp_code
    user.otp_expires_at = otp_expires_at
    await db.commit()

    # TODO: Send OTP via email/SMS
    # For now, print to console (remove in production)
    print(f"OTP for {user.email or user.phone}: {otp_code}")

    return SendOTPSuccess(
        message=f"OTP sent successfully to your {'email' if data.email else 'phone'}"
    )
