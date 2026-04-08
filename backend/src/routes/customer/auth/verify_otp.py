# apps/plaza_customer/auth/verify_otp.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.schemas_customer.auth.verify_otp import VerifyOTPRequest, VerifyOTPSuccess, VerifyOTPResponse
from sqlalchemy.orm import Session
from models.user import Users
from core.security import create_access_token, create_refresh_token
from database import get_db
from datetime import datetime

router = APIRouter()


@router.post('/', response_model=VerifyOTPSuccess)
async def verify_otp(
    data: VerifyOTPRequest,
    db: Session = Depends(get_db)
):
    # Find user by email or phone
    user = None
    if data.email:
        user = db.query(Users).filter(Users.email == data.email).first()
    elif data.phone:
        user = db.query(Users).filter(Users.phone == data.phone).first()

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

    db.commit()
    db.refresh(user)

    # Generate tokens
    access_token = create_access_token(
        data={"sub": user.id, "role": user.role})
    refresh_token = create_refresh_token(data={"sub": user.id})

    # Update refresh token
    user.refresh_token = refresh_token
    db.commit()

    return VerifyOTPSuccess(
        message="OTP verified successfully",
        data=VerifyOTPResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer",
            user_id=user.id,
            is_verified=user.is_verified
        )
    )
