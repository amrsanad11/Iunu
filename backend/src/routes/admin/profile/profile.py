"""Admin Profile Routes - Manage admin user profiles"""

from fastapi import APIRouter, Depends, status, HTTPException, UploadFile, File, Body
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from passlib.context import CryptContext

from models.postgresql.users import Users
from core.dependencies import require_role
from core.upload import save_image
from databases_connection.postgres_db import get_db
from schemas.admin.schemas_seller.profile.profile_schemas import (
    UpdateProfileRequest,
    ChangePasswordRequest,
    UpdateBankDetailsRequest,
    ProfileResponse,
    ProfileUpdateResponse,
    AvatarUploadResponse,
    PasswordChangeResponse,
    BankDetailsResponse,
)

router = APIRouter()
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


@router.get("/details", response_model=ProfileResponse)
async def get_admin_profile(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get admin profile"""
    return {
        "status": "success",
        "message": "Profile retrieved successfully",
        "data": {
            "id": current_user.id,
            "full_name": current_user.full_name,
            "email": current_user.email,
            "phone": current_user.phone,
            "avatar_url": current_user.avatar_url,
            "role": current_user.role,
            "is_active": current_user.is_active,
            "is_verified": current_user.is_verified,
            "email_verified": (
                current_user.email_verified
                if hasattr(current_user, "email_verified")
                else False
            ),
            "phone_verified": (
                current_user.phone_verified
                if hasattr(current_user, "phone_verified")
                else False
            ),
            "created_at": (
                current_user.created_at.isoformat() if current_user.created_at else None
            ),
            "last_login_at": (
                current_user.last_login_at.isoformat()
                if current_user.last_login_at
                else None
            ),
        },
    }


@router.put("/update", response_model=ProfileUpdateResponse)
async def update_admin_profile(
    request: UpdateProfileRequest,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Update admin profile"""
    if request.full_name:
        current_user.full_name = request.full_name

    if request.email:
        # Check if email already exists
        result = await db.execute(
            select(Users)
            .filter(Users.email == request.email, Users.id != current_user.id)
        )
        existing = result.scalar_one_or_none()
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST, detail="Email already in use"
            )
        current_user.email = request.email
        if hasattr(current_user, "email_verified"):
            current_user.email_verified = False

    if request.phone:
        # Check if phone already exists
        result = await db.execute(
            select(Users)
            .filter(Users.phone == request.phone, Users.id != current_user.id)
        )
        existing = result.scalar_one_or_none()
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST, detail="Phone already in use"
            )
        current_user.phone = request.phone
        if hasattr(current_user, "phone_verified"):
            current_user.phone_verified = False

    await db.commit()
    await db.refresh(current_user)

    return {
        "status": "success",
        "message": "Profile updated successfully",
        "data": {
            "id": current_user.id,
            "full_name": current_user.full_name,
            "email": current_user.email,
            "phone": current_user.phone,
        },
    }


@router.post("/avatar", response_model=AvatarUploadResponse)
async def upload_admin_avatar(
    file: UploadFile = File(...),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Upload admin avatar"""
    # Validate file type
    if not file.content_type.startswith("image/"): #type: ignore
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="File must be an image"
        )

    file_path = await save_image(file, resize=(400, 400))

    # Ensure it's a string
    file_path = str(file_path).strip()
    if isinstance(file_path, list):
        file_path = file_path[0]

    current_user.avatar_url = f"/{file_path}"
    await db.commit()
    await db.refresh(current_user)

    return {
        "status": "success",
        "message": "Avatar uploaded successfully",
        "data": {"avatar_url": current_user.avatar_url},
    }


@router.post("/change-password", response_model=PasswordChangeResponse)
async def admin_change_password(
    request: ChangePasswordRequest,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Change admin password"""
    # Verify current password
    if not pwd_context.verify(request.current_password, current_user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Current password is incorrect",
        )

    # Check if new password is same as current
    if pwd_context.verify(request.new_password, current_user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="New password must be different from current password",
        )

    # Hash and update password
    current_user.password_hash = pwd_context.hash(request.new_password)
    await db.commit()

    return {"status": "success", "message": "Password changed successfully"}


@router.put("/update/bank-details", response_model=BankDetailsResponse)
async def update_bank_details(
    request: UpdateBankDetailsRequest,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Update bank details for payouts"""
    # TODO: Store bank details in a separate table or in user metadata
    # For now, we'll store in user metadata if available
    if not hasattr(current_user, "metadata"):
        current_user.metadata = {}  # type: ignore
    
    current_user.metadata["bank_details"] = {  # type: ignore
        "bank_name": request.bank_name,
        "account_number": request.account_number,
        "account_holder_name": request.account_holder_name,
        "iban": request.iban,
        "swift_code": request.swift_code,
    }
    await db.commit()
    await db.refresh(current_user)
    # If user model has metadata field, store there
    # Otherwise, this would need a separate bank_details table
    
    # Retrieve directly from metadata for response to avoid stale object issues
    val_bank = current_user.metadata.get("bank_details", {}) # type: ignore

    return {
        "status": "success",
        "message": "Bank details updated successfully",
        "data": {
            "bank_name": val_bank.get("bank_name"),
            "account_holder_name": val_bank.get("account_holder_name"),
            "account_number_last4": (
                val_bank.get("account_number")[-4:] if val_bank.get("account_number") else None
            ),
        },
    }


@router.get("/get/bank-details", response_model=BankDetailsResponse)
async def get_bank_details(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get bank details"""
    # TODO: Retrieve from database
    # For now, return placeholder
    bank_details = {}
    if hasattr(current_user, "metadata") and current_user.metadata and "bank_details" in current_user.metadata:
        bank_details = current_user.metadata["bank_details"] # type: ignore

    if not bank_details:
        return {
            "status": "success",
            "message": "Bank details retrieved",
            "data": {
                "bank_name": None,
                "account_holder_name": None,
                "account_number_last4": None,
                "has_bank_details": False, # Changed to False since empty
            },
        }
    
    return {
        "status": "success",
        "message": "Bank details retrieved",
        "data": {
            "bank_name": bank_details.get("bank_name"),
            "account_holder_name": bank_details.get("account_holder_name"),
            "account_number_last4": bank_details.get("account_number")[-4:] if bank_details.get("account_number") else None, # type: ignore
            "iban": bank_details.get("iban"),
            "has_bank_details": True,
        },
    }
