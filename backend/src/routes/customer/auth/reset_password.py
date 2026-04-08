# apps/plaza_customer/auth/reset_password.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.auth.reset_password import (
    RequestPasswordResetRequest,
    ResetPasswordRequest,
    PasswordResetSuccess
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from core.hashing import hash_password
from databases_connection.postgres_db import get_db
from datetime import datetime, timedelta
import secrets

router = APIRouter()


def generate_reset_token() -> str:
    """Generate secure reset token"""
    return secrets.token_urlsafe(32)


@router.post('/request', response_model=PasswordResetSuccess)
async def request_password_reset(
    data: RequestPasswordResetRequest,
    db: AsyncSession = Depends(get_db)
):
    # Find user by email
    result = await db.execute(select(Users).filter(Users.email == data.email))
    user = result.scalar_one_or_none()

    if not user:
        # Don't reveal if email exists for security
        return PasswordResetSuccess(
            message="If the email exists, a password reset link has been sent"
        )

    # Generate reset token
    reset_token = generate_reset_token()
    reset_expires = datetime.utcnow() + timedelta(hours=1)

    # Update user
    user.reset_password_token = reset_token
    user.reset_password_expires = reset_expires
    await db.commit()

    # TODO: Send reset email
    # For now, print to console (remove in production)
    print(f"Password reset token for {user.email}: {reset_token}")

    return PasswordResetSuccess(
        message="If the email exists, a password reset link has been sent"
    )


@router.post('/reset', response_model=PasswordResetSuccess)
async def reset_password(
    data: ResetPasswordRequest,
    db: AsyncSession = Depends(get_db)
):
    # Find user by reset token
    result = await db.execute(select(Users).filter(
        Users.reset_password_token == data.token
    ))
    user = result.scalar_one_or_none()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired reset token"
        )

    # Check if token is expired
    if user.reset_password_expires and user.reset_password_expires < datetime.utcnow():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Reset token has expired"
        )

    # Update password
    user.password_hash = hash_password(data.new_password)
    user.reset_password_token = None
    user.reset_password_expires = None
    user.refresh_token = None  # Invalidate all sessions
    await db.commit()

    return PasswordResetSuccess(
        message="Password reset successfully"
    )
