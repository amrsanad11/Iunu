# core/permissions.py
from enum import Enum
from typing import List, Dict


class Permission(str, Enum):
    """Permission constants"""
    # User permissions
    USER_READ = "user:read"
    USER_WRITE = "user:write"
    USER_DELETE = "user:delete"

    # Product permissions
    PRODUCT_READ = "product:read"
    PRODUCT_WRITE = "product:write"
    PRODUCT_DELETE = "product:delete"
    PRODUCT_APPROVE = "product:approve"

    # Order permissions
    ORDER_READ = "order:read"
    ORDER_WRITE = "order:write"
    ORDER_DELETE = "order:delete"
    ORDER_MANAGE = "order:manage"

    # Category permissions
    CATEGORY_READ = "category:read"
    CATEGORY_WRITE = "category:write"
    CATEGORY_DELETE = "category:delete"

    # Coupon permissions
    COUPON_READ = "coupon:read"
    COUPON_WRITE = "coupon:write"
    COUPON_DELETE = "coupon:delete"

    # Review permissions
    REVIEW_READ = "review:read"
    REVIEW_WRITE = "review:write"
    REVIEW_DELETE = "review:delete"
    REVIEW_MODERATE = "review:moderate"

    # Admin permissions
    ADMIN_PANEL = "admin:panel"
    ADMIN_MANAGE = "admin:manage"

    # System permissions
    SYSTEM_SETTINGS = "system:settings"
    SYSTEM_LOGS = "system:logs"


# Role-Permission mapping
ROLE_PERMISSIONS: Dict[str, List[Permission]] = {
    "customer": [
        Permission.PRODUCT_READ,
        Permission.CATEGORY_READ,
        Permission.ORDER_READ,
        Permission.ORDER_WRITE,
        Permission.REVIEW_READ,
        Permission.REVIEW_WRITE,
        Permission.COUPON_READ,
    ],
    "seller": [
        Permission.PRODUCT_READ,
        Permission.PRODUCT_WRITE,
        Permission.PRODUCT_DELETE,
        Permission.CATEGORY_READ,
        Permission.ORDER_READ,
        Permission.ORDER_WRITE,
        Permission.ORDER_MANAGE,
        Permission.REVIEW_READ,
    ],
    "delivery": [
        Permission.ORDER_READ,
        Permission.ORDER_WRITE,
        Permission.ORDER_MANAGE,
    ],
    "admin": [
        Permission.USER_READ,
        Permission.USER_WRITE,
        Permission.USER_DELETE,
        Permission.PRODUCT_READ,
        Permission.PRODUCT_WRITE,
        Permission.PRODUCT_DELETE,
        Permission.PRODUCT_APPROVE,
        Permission.ORDER_READ,
        Permission.ORDER_WRITE,
        Permission.ORDER_DELETE,
        Permission.ORDER_MANAGE,
        Permission.CATEGORY_READ,
        Permission.CATEGORY_WRITE,
        Permission.CATEGORY_DELETE,
        Permission.COUPON_READ,
        Permission.COUPON_WRITE,
        Permission.COUPON_DELETE,
        Permission.REVIEW_READ,
        Permission.REVIEW_WRITE,
        Permission.REVIEW_DELETE,
        Permission.REVIEW_MODERATE,
        Permission.ADMIN_PANEL,
    ],
    "super_admin": [
        # Super admin has all permissions
        Permission.USER_READ,
        Permission.USER_WRITE,
        Permission.USER_DELETE,
        Permission.PRODUCT_READ,
        Permission.PRODUCT_WRITE,
        Permission.PRODUCT_DELETE,
        Permission.PRODUCT_APPROVE,
        Permission.ORDER_READ,
        Permission.ORDER_WRITE,
        Permission.ORDER_DELETE,
        Permission.ORDER_MANAGE,
        Permission.CATEGORY_READ,
        Permission.CATEGORY_WRITE,
        Permission.CATEGORY_DELETE,
        Permission.COUPON_READ,
        Permission.COUPON_WRITE,
        Permission.COUPON_DELETE,
        Permission.REVIEW_READ,
        Permission.REVIEW_WRITE,
        Permission.REVIEW_DELETE,
        Permission.REVIEW_MODERATE,
        Permission.ADMIN_PANEL,
        Permission.ADMIN_MANAGE,
        Permission.SYSTEM_SETTINGS,
        Permission.SYSTEM_LOGS,
    ],
}


def has_permission(role: str, permission: Permission) -> bool:
    """Check if a role has a specific permission"""
    return permission in ROLE_PERMISSIONS.get(role, [])


def get_role_permissions(role: str) -> List[Permission]:
    """Get all permissions for a role"""
    return ROLE_PERMISSIONS.get(role, [])
