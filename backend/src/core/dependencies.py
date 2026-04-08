# core/dependencies.py
from typing import Optional
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from database import get_db
from models.user import Users
from core.security import verify_token
from core.exceptions import AuthenticationError, AuthorizationError
from core.permissions import Permission, has_permission

security = HTTPBearer()


async def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
) -> Users:
    """Get current authenticated user from JWT token"""
    token = credentials.credentials
    payload = verify_token(token, token_type="access")

    if payload is None:
        raise AuthenticationError("Invalid or expired token")

    user_id: str = payload.get("sub")
    if user_id is None:
        raise AuthenticationError("Invalid token payload")

    user = db.query(Users).filter(Users.id == user_id).first()
    if user is None:
        raise AuthenticationError("User not found")

    return user


async def get_current_active_user(
    current_user: Users = Depends(get_current_user)
) -> Users:
    """Get current active user"""
    if not current_user.is_active:
        raise AuthorizationError("User account is inactive")
    return current_user


async def get_current_verified_user(
    current_user: Users = Depends(get_current_active_user)
) -> Users:
    """Get current verified user"""
    if not current_user.is_verified:
        raise AuthorizationError("User account is not verified")
    return current_user


def require_role(*allowed_roles: str):
    """Dependency factory to require specific roles"""
    async def role_checker(current_user: Users = Depends(get_current_active_user)) -> Users:
        if current_user.role not in allowed_roles:
            raise AuthorizationError(
                f"Access denied. Required roles: {', '.join(allowed_roles)}")
        return current_user
    return role_checker


def require_permission(*required_permissions: Permission):
    """Dependency factory to require specific permissions"""
    async def permission_checker(current_user: Users = Depends(get_current_active_user)) -> Users:
        for permission in required_permissions:
            if not has_permission(current_user.role, permission):
                raise AuthorizationError(
                    f"Access denied. Missing permission: {permission.value}")
        return current_user
    return permission_checker


# Convenience dependencies for common roles
require_customer = require_role("customer")
require_seller = require_role("seller")
require_delivery = require_role("delivery")
require_admin = require_role("admin", "super_admin")
require_super_admin = require_role("super_admin")
