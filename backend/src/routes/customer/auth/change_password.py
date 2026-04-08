# apps/plaza_customer/auth/change_password.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.auth.change_password import ChangePasswordRequest, ChangePasswordSuccess
from sqlalchemy.ext.asyncio import AsyncSession
from models.postgresql.users import Users
from core.hashing import verify_password, hash_password
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db

router = APIRouter()


@router.post('/', response_model=ChangePasswordSuccess)
async def change_password(
    data: ChangePasswordRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    # Verify old password
    if not verify_password(data.old_password, current_user.password_hash): #type: ignore
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Current password is incorrect"
        )

    # Update to new password
    current_user.password_hash = hash_password(data.new_password)
    current_user.refresh_token = None  # Invalidate all sessions
    await db.commit()

    return ChangePasswordSuccess(
        message="Password changed successfully. Please login again."
    )
