# apps/plaza_admin/user/users.py
from fastapi import APIRouter, Depends, Form, status, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func
from models.postgresql.users import Users
from core.dependencies import require_role
from core.hashing import hash_password
from databases_connection.postgres_db import get_db
import uuid
from typing import Optional
from sqlalchemy import delete

router = APIRouter()


@router.get("/list")
async def list_users(
    page: int = 1,
    limit: int = 20,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """List all users"""
    query = select(Users)
    # if role:
    #     query = query.filter(Users.role == role)

    # Calculate total count asynchronously
    count_query = select(func.count()).select_from(query.subquery())
    total_count = (await db.execute(count_query)).scalar() or 0

    if page:
        query = query.offset((page - 1) * limit).limit(limit)

    result = await db.execute(query)
    users = result.scalars().all()

    return {
        "status": "success",
        "data": {
            "users": [
                {
                    "id": u.id,
                    "full_name": u.full_name,
                    "email": u.email,
                    "phone": u.phone,
                    "role": u.role,
                    "is_active": u.is_active,
                    "is_verified": u.is_verified,
                    "created_at": u.created_at,
                }
                for u in users
            ],
            "total": len(users),
            "number_of_all": total_count,
            "page": page,
            "limit": limit,
            "number_of_pages": (total_count + limit - 1) // limit,
        },
    }


@router.post("/create")
async def create_user(
    full_name: str = Form(...),
    email: str = Form(...),
    phone: str = Form(...),
    password: str = Form(...),
    role: str = Form(...),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Create new user"""
    # Check if email exists
    result = await db.execute(select(Users).filter(Users.email == email))
    if result.scalar_one_or_none():
        raise HTTPException(status_code=400, detail="Email already exists")

    user = Users(
        id=str(uuid.uuid4()),
        full_name=full_name,
        email=email,
        phone=phone,
        password_hash=hash_password(password),
        role=role,
        is_active=True,
        is_verified=True,
    )

    db.add(user)
    await db.commit()

    return {"status": "success", "message": "User created"}


@router.put("/update/{user_id}")
async def update_user(
    user_id: str,
    full_name: Optional[str] = None,
    email: Optional[str] = None,
    phone: Optional[str] = None,
    role: Optional[str] = None,
    password: Optional[str] = None,
    is_active: Optional[bool] = None,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Update user"""
    result = await db.execute(select(Users).filter(Users.id == user_id))
    user = result.scalar_one_or_none()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    if full_name:
        user.full_name = full_name
    if email:
        user.email = email
    if phone:
        user.phone = phone
    if role:
        user.role = role
    if password:
        user.password_hash = hash_password(password)
    if is_active is not None:
        user.is_active = is_active

    await db.commit()
    return {"status": "success", "message": "User updated"}


@router.delete("/delete/{user_id}")
async def delete_user(
    user_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):

    try:
        result = await db.execute(delete(Users).where(Users.id == user_id))

        if result.rowcount == 0:
            raise HTTPException(status_code=404, detail="User not found")

        await db.commit()

        return {"status": "success", "message": "User deleted"}

    except Exception as e:
        await db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


# @router.delete('/delete/{user_id}')
# async def delete_user(
#     user_id: str,
#     current_user: Users = Depends(require_role("admin")),
#     db: AsyncSession = Depends(get_db)
# ):
#     """Delete user"""
#     result = await db.execute(select(Users).filter(Users.id == user_id))
#     user = result.scalar_one_or_none()
#     if not user:
#         raise HTTPException(status_code=404, detail="User not found")

#     await db.delete(user)
#     await db.commit()
#     return {"status": "success", "message": "User deleted"}


@router.post("/activate/{user_id}")
async def activate_user(
    user_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Activate user"""
    result = await db.execute(select(Users).filter(Users.id == user_id))
    user = result.scalar_one_or_none()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    user.is_active = True
    await db.commit()
    return {"status": "success", "message": "User activated"}


@router.post("/deactivate/{user_id}")
async def deactivate_user(
    user_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Deactivate user"""
    result = await db.execute(select(Users).filter(Users.id == user_id))
    user = result.scalar_one_or_none()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    user.is_active = False
    await db.commit()
    return {"status": "success", "message": "User deactivated"}


@router.post("/verify/{user_id}")
async def verify_user(
    user_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Verify user"""
    result = await db.execute(select(Users).filter(Users.id == user_id))
    user = result.scalar_one_or_none()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    user.is_verified = True
    user.email_verified = True
    user.phone_verified = True
    await db.commit()
    return {"status": "success", "message": "User verified"}
