from fastapi import APIRouter, Depends, status, HTTPException
from schemas.schemas_customer.auth.login import (
    LoginResponse,
    LoginRequest,
    LoginSuccess,
)
from sqlalchemy.orm import Session
from models.user import Users
from core.hashing import verify_password
from core.security import create_access_token, create_refresh_token
from database import get_db
from datetime import datetime

router = APIRouter()


@router.post("/", response_model=LoginSuccess)
async def login(data: LoginRequest, db: Session = Depends(get_db)):
    # Find user by email or phone
    user = None
    if data.email:
        user = db.query(Users).filter(Users.email == data.email).first()
    elif data.phone:
        user = db.query(Users).filter(Users.phone == data.phone).first()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials"
        )

    if not verify_password(data.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials"
        )

    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED, detail="User account is inactive"
        )

    # if not user.is_verified:
    #     raise HTTPException(
    #         status_code=status.HTTP_401_UNAUTHORIZED,
    #         detail="User account is not verified"
    #     )

    # Generate JWT tokens
    access_token = create_access_token(data={"sub": user.id, "role": user.role})
    refresh_token = create_refresh_token(data={"sub": user.id})

    # Update last login timestamp
    user.last_login_at = datetime.utcnow()
    user.refresh_token = refresh_token
    db.commit()

    return LoginSuccess(
        message="Login successful",
        data=LoginResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer",
            user_id=user.id,
            full_name=user.full_name,
            phone=user.phone,
            email=user.email,
            is_active=user.is_active,
            role=user.role,
            avatar_url=user.avatar_url,
        ),
    )
