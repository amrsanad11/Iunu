# apps/plaza_customer/auth/verify_otp.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.auth.verify_otp import VerifyOTPRequest, VerifyOTPSuccess, VerifyOTPResponse
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from core.security import create_access_token, create_refresh_token
from databases_connection.postgres_db import get_db
from datetime import datetime

router = APIRouter()


@router.post('/', response_model=VerifyOTPSuccess)
async def verify_otp(
    data: VerifyOTPRequest,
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

    # Check if OTP is valid
    if not user.otp_code or user.otp_code != data.otp_code:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid OTP code"
        )

    # Check if OTP is expired
    if user.otp_expires_at and user.otp_expires_at < datetime.utcnow():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="OTP code has expired"
        )

    # Mark user as verified
    user.is_verified = True
    if data.email:
        user.email_verified = True
    if data.phone:
        user.phone_verified = True

    # Clear OTP
    user.otp_code = None
    user.otp_expires_at = None

    await db.commit()
    await db.refresh(user)

    # Generate tokens
    access_token = create_access_token(
        data={"sub": str(user.id), "role": user.role})
    refresh_token = create_refresh_token(data={"sub": str(user.id)})

    # Update refresh token
    user.refresh_token = refresh_token
    await db.commit()

    return VerifyOTPSuccess(
        message="OTP verified successfully",
        data=VerifyOTPResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer",
            user_id=str(user.id),
            is_verified=user.is_verified
        )
    )
