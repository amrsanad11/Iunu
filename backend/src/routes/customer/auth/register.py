from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.auth.register import (
    RegisterRequest,
    RegisterSuccess,
    RegisterResponse,
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from core.hashing import hash_password
from core.security import create_access_token, create_refresh_token
from databases_connection.postgres_db import get_db
import uuid
from datetime import datetime, timedelta
import random
from fastapi import UploadFile, File
from core.upload import save_image
from typing import Optional

router = APIRouter()


def generate_otp() -> str:
    """Generate 6-digit OTP"""
    return str(random.randint(100000, 999999))


@router.post("/", response_model=RegisterSuccess)
async def register(
    data: RegisterRequest,
    file: Optional[UploadFile] = File(...),
    db: AsyncSession = Depends(get_db),
):
    # Check if email already exists
    if data.email:
        result = await db.execute(select(Users).filter(Users.email == data.email))
        user = result.scalar_one_or_none()
        if user:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST, detail="Email already exists"
            )

    # Check if phone already exists
    if data.phone:
        result = await db.execute(select(Users).filter(Users.phone == data.phone))
        user = result.scalar_one_or_none()
        if user:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Phone number already exists",
            )

    # Generate OTP for verification
    otp_code = generate_otp()
    otp_expires_at = datetime.utcnow() + timedelta(minutes=10)

    # Create new user
    user = Users(
        id=str(uuid.uuid4()),
        phone=data.phone,
        email=data.email,
        full_name=data.full_name,
        is_active=True,
        is_verified=False,  # Require verification
        role=data.role.value if data.role else "customer",
        password_hash=hash_password(data.password),
        avatar_url=save_image(file) if file else None,
        otp_code=otp_code,
        otp_expires_at=otp_expires_at,
    )


    db.add(user)
    await db.commit()
    await db.refresh(user)

    # Generate tokens (convert UUID to string for JSON serialization)
    access_token = create_access_token(data={"sub": str(user.id), "role": user.role})
    refresh_token = create_refresh_token(data={"sub": str(user.id)})

    # Update refresh token
    user.refresh_token = refresh_token
    await db.commit()

    # TODO: Send OTP via email/SMS
    # For now, we'll return it in response (remove in production)
    print(f"OTP for {user.email or user.phone}: {otp_code}")

    return RegisterSuccess(
        status="success",
        message="Register successful",
        data=RegisterResponse(
            id=str(user.id),  # Convert UUID to string
            full_name=user.full_name,
            email=user.email,
            phone=user.phone,
            role=user.role,
            avatar_url=user.avatar_url,
            is_active=user.is_active, #type:ignore
            created_at=user.created_at,
            access_token=access_token,
            refresh_token=refresh_token,
        ),
    )
