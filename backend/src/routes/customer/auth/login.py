from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.auth.login import (
    LoginResponse,
    LoginRequest,
    LoginSuccess,
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from core.hashing import verify_password
from core.security import create_access_token, create_refresh_token
from databases_connection.postgres_db import get_db
from datetime import datetime 
from zoneinfo import ZoneInfo


router = APIRouter()


# @router.post("/", response_model=LoginSuccess)
# async def login(data: LoginRequest, db: AsyncSession = Depends(get_db)):
#     # Find user by email or phone
#     user = None
#     if data.email:
#         result = await db.execute(select(Users).filter(Users.email == data.email))
#         user = result.scalar_one_or_none()
#     elif data.phone:
#         result = await db.execute(select(Users).filter(Users.phone == data.phone))
#         user = result.scalar_one_or_none()

#     if not user:
#         raise HTTPException(
#             status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid email or phone"
#         )

#     if not verify_password(data.password, user.password_hash):
#         raise HTTPException(
#             status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid password"
#         )

#     if not user.is_active:
#         raise HTTPException(
#             status_code=status.HTTP_401_UNAUTHORIZED, detail="User account is inactive"
#         )

#     # if not user.is_verified:
#     #     raise HTTPException(
#     #         status_code=status.HTTP_401_UNAUTHORIZED,
#     #         detail="User account is not verified"
#     #     )

#     # Generate JWT tokens
#     # Convert UUID to string for JSON serialization
#     access_token = create_access_token(data={"sub": str(user.id), "role": user.role})
#     refresh_token = create_refresh_token(data={"sub": str(user.id)})

#     # Update last login timestamp
#     user.last_login_at = datetime.utcnow()
#     user.refresh_token = refresh_token
#     await db.commit()

#     return LoginSuccess(
#         message="Login successful",
#         data=LoginResponse(
#             access_token=access_token,
#             refresh_token=refresh_token,
#             token_type="bearer",
#             user_id=str(user.id),
#             full_name=user.full_name,
#             phone=user.phone,
#             email=user.email,
#             is_active=user.is_active,
#             role=user.role,
#             avatar_url=user.avatar_url,
#         ),
#     )


@router.post("/", response_model=LoginSuccess)
async def login(data: LoginRequest, db: AsyncSession = Depends(get_db)):

    query = select(Users)

    if data.email:
        query = query.where(Users.email == data.email)
    elif data.phone:
        query = query.where(Users.phone == data.phone)
    else:
        raise HTTPException(
            status_code=400,
            detail="Email or phone is required"
        )

    result = await db.execute(query)
    user = result.scalar_one_or_none()

    if not user or not verify_password(data.password, user.password_hash): #type:ignore
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid credentials"
        )

    if not user.is_active:
        raise HTTPException(
            status_code=403,
            detail="Account is inactive"
        )

    access_token = create_access_token(
        data={
            "sub": str(user.id),
            "role": user.role,
            "type": "access",
        }
    )

    refresh_token = create_refresh_token(
        data={
            "sub": str(user.id),
            "type": "refresh",
        }
    )

    # user.last_login_at = datetime.now(ZoneInfo("Africa/Cairo"))
    await db.commit()

    return LoginSuccess(
        message="Login successful",
        data=LoginResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer",
            user_id=str(user.id),
            full_name=user.full_name,
            phone=user.phone,
            email=user.email,
            is_active=user.is_active,
            role=user.role,
            avatar_url=user.avatar_url,
        ),
    )
