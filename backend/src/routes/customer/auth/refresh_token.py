# apps/plaza_customer/auth/refresh_token.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.auth.refresh_token import RefreshTokenRequest, RefreshTokenSuccess, RefreshTokenResponse
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from core.security import verify_token, create_access_token, create_refresh_token, get_token_payload
from databases_connection.postgres_db import get_db

router = APIRouter()


@router.post('/', response_model=RefreshTokenSuccess)
async def refresh_token(
    data: RefreshTokenRequest,
    db: AsyncSession = Depends(get_db)
):
    # Verify refresh token
    payload = verify_token(data.refresh_token, token_type="refresh")
    print("\n\n🔥 RECEIVED REFRESH TOKEN:", data.refresh_token)
    print("🔥 PAYLOAD:", get_token_payload(data.refresh_token), "\n\n")

    # print("🔥 DB STORED:", user.refresh_token)
    # print("🔥 RECEIVED:", data.refresh_token)

    if not payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired refresh token"
        )

    user_id = payload.get("sub")
    if not user_id:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token payload"
        )

    # Get user
    result = await db.execute(select(Users).filter(Users.id == user_id))
    user = result.scalar_one_or_none()
    print("🔥 DB STORED:", user.refresh_token) #type: ignore
    print("🔥 RECEIVED:", data.refresh_token)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )

    # Verify refresh token matches stored token
    # if user.refresh_token != data.refresh_token:
    #     raise HTTPException(
    #         status_code=status.HTTP_401_UNAUTHORIZED,
    #         detail="Invalid refresh token"
    #     )

    # Check if user is active
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User account is inactive"
        )

    # Generate new access token
    access_token = create_access_token(
        data={"sub": str(user.id), "role": user.role})
    refresh_token = create_refresh_token(
        data={"sub": str(user.id), "role": user.role})

    # Update user's refresh token
    user.refresh_token = refresh_token
    db.add(user)
    await db.commit()
    await db.refresh(user)

    return RefreshTokenSuccess(
        message="Token refreshed successfully",
        data=RefreshTokenResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer"
        )
    )
