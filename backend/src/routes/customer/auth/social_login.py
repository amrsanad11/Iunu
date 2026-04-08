# apps/plaza_customer/auth/social_login.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.schemas_customer.auth.social_login import SocialLoginRequest, SocialLoginSuccess, SocialLoginResponse
from sqlalchemy.orm import Session
from models.user import Users
from core.security import create_access_token, create_refresh_token
from database import get_db
import uuid
from datetime import datetime
from fastapi import UploadFile, File

router = APIRouter()


@router.post('/', response_model=SocialLoginSuccess)
async def social_login(
    data: SocialLoginRequest,
    file: UploadFile = File(...),
    db: Session = Depends(get_db)
):
    # Find user by provider ID
    user = None
    is_new_user = False

    if data.provider.value == "google":
        user = db.query(Users).filter(
            Users.google_id == data.provider_id).first()
    elif data.provider.value == "apple":
        user = db.query(Users).filter(
            Users.apple_id == data.provider_id).first()
    elif data.provider.value == "facebook":
        user = db.query(Users).filter(
            Users.facebook_id == data.provider_id).first()

    # If user doesn't exist, create new user
    if not user:
        is_new_user = True

        # Check if email already exists
        if data.email:
            existing_user = db.query(Users).filter(
                Users.email == data.email).first()
            if existing_user:
                # Link social account to existing user
                user = existing_user
                is_new_user = False
            else:
                # Create new user
                user = Users(
                    id=str(uuid.uuid4()),
                    email=data.email,
                    full_name=data.full_name or "User",
                    avatar_url=data.avatar_url,
                    is_active=True,
                    is_verified=True,  # Social accounts are pre-verified
                    email_verified=True if data.email else False,
                    role="customer"
                )
        else:
            # Create user without email
            user = Users(
                id=str(uuid.uuid4()),
                full_name=data.full_name or "User",
                avatar_url=data.avatar_url,
                is_active=True,
                is_verified=True,
                role="customer"
            )

        # Set provider ID
        if data.provider.value == "google":
            user.google_id = data.provider_id
        elif data.provider.value == "apple":
            user.apple_id = data.provider_id
        elif data.provider.value == "facebook":
            user.facebook_id = data.provider_id

        db.add(user)
        db.commit()
        db.refresh(user)
    else:
        # Update last login
        user.last_login_at = datetime.utcnow()

        # Update avatar if provided
        if data.avatar_url:
            user.avatar_url = data.avatar_url

        db.commit()

    # Generate tokens
    access_token = create_access_token(
        data={"sub": user.id, "role": user.role})
    refresh_token = create_refresh_token(data={"sub": user.id})

    # Update refresh token
    user.refresh_token = refresh_token
    db.commit()

    return SocialLoginSuccess(
        message="Social login successful",
        data=SocialLoginResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer",
            user_id=user.id,
            full_name=user.full_name,
            email=user.email,
            phone=user.phone,
            role=user.role,
            avatar_url=user.avatar_url,
            is_new_user=is_new_user
        )
    )
