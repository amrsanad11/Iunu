# apps/plaza_customer/profile/profile.py
from fastapi import APIRouter, Depends, status, HTTPException, UploadFile, File
from schemas.customer.profile.get_profile import ProfileSuccess, ProfileResponse
from schemas.customer.profile.update_profile import (
    UpdateProfileRequest,
    UpdateProfileSuccess,
    UpdateProfileResponse,
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from core.dependencies import get_current_active_user
from core.upload import save_image
from databases_connection.postgres_db import get_db

router = APIRouter()


@router.get("/alldata", response_model=ProfileSuccess)
async def get_profile(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Get user profile"""
    return ProfileSuccess(
        message="Profile retrieved successfully",
        data=ProfileResponse(
            # user_id=current_user.id,
            full_name=current_user.full_name,
            email=current_user.email,
            phone_number=current_user.phone,
            avatar_url=current_user.avatar_url,
            role=current_user.role,
            is_active=current_user.is_active,
            is_verified=current_user.is_verified,
            email_verified=current_user.email_verified,
            phone_verified=current_user.phone_verified,
            created_at=current_user.created_at,
            updated_at=current_user.updated_at,
            last_login_at=current_user.last_login_at,
            google_id=current_user.google_id,
            apple_id=current_user.apple_id,
            facebook_id=current_user.facebook_id,
            # metadata=current_user.metadata, 
        ),
    )


@router.put("/update", response_model=UpdateProfileSuccess)
async def update_profile(
    data: UpdateProfileRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Update user profile"""
    # Update fields
    if data.full_name:
        current_user.full_name = data.full_name
    if data.email:
        # Check if email already exists
        result = await db.execute(
            select(Users).filter(Users.email == data.email, Users.id != current_user.id)
        )
        existing = result.scalar_one_or_none()
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST, detail="Email already in use"
            )
        current_user.email = data.email
        current_user.email_verified = False  # Require re-verification

    if data.phone_number:
        # Check if phone already exists
        result = await db.execute(
            select(Users).filter(Users.phone == data.phone_number, Users.id != current_user.id)
        )
        existing = result.scalar_one_or_none()
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST, detail="Phone already in use"
            )
        current_user.phone = data.phone_number
        current_user.phone_verified = False  # Require re-verification

    await db.commit()
    await db.refresh(current_user)

    return UpdateProfileSuccess(
        status="success",
        message="Profile updated successfully",
        data=UpdateProfileResponse(
            user_id=str(current_user.id),
            full_name=current_user.full_name,
            email=current_user.email,
            phone_number=current_user.phone,
            avatar_url=current_user.avatar_url,
            role=current_user.role,
            is_active=current_user.is_active,
            is_verified=current_user.is_verified,
            email_verified=current_user.email_verified,
            phone_verified=current_user.phone_verified,
            created_at=current_user.created_at,
            updated_at=current_user.updated_at,
            last_login_at=current_user.last_login_at,
            google_id=current_user.google_id,
            apple_id=current_user.apple_id,
            facebook_id=current_user.facebook_id,
            # metadata=current_user.metadata,
        ),
    )


@router.post("/avatar")
async def upload_avatar(
    file: UploadFile = File(...),
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Upload user avatar"""
    # Save image
    file_path = await save_image(file, resize=(400, 400))

    # Update user
    current_user.avatar_url = f"/{file_path}"
    await db.commit()
    await db.refresh(current_user)

    return {
        "status": "success",
        "message": "Avatar uploaded successfully",
        "data": {"avatar_url": current_user.avatar_url},
    }
