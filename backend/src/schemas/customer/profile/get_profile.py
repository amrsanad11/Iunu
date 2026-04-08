from pydantic import BaseModel
from typing import Optional
from datetime import datetime
from pydantic import EmailStr
from typing import Literal
# from __future__ import annotations


class ProfileRequest(BaseModel):
    user_id: Optional[int] = None
    phone_number: Optional[str] = None
    email: Optional[EmailStr] = None
    # username: Optional[str] = None


class ProfileResponse(BaseModel):
    phone_number: Optional[str] = None
    email: Optional[EmailStr] = None
    full_name: Optional[str] = None
    avatar_url: Optional[str] = None
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None
    user_id: Optional[int] = None
    # username: Optional[str] = None
    role: Optional[str] = None
    is_active: Optional[int] = None
    is_verified: Optional[int] = None
    email_verified: Optional[int] = None
    phone_verified: Optional[int] = None
    google_id: Optional[str] = None
    apple_id: Optional[str] = None
    facebook_id: Optional[str] = None
    metadata_: Optional[str] = None
    last_login_at: Optional[datetime] = None
    # addresses: Optional[list['AddressResponse']] = None
    # carts: Optional[list['CartResponse']] = None
    # notifications: Optional[list['NotificationResponse']] = None
    # orders: Optional[list['OrderResponse']] = None
    # orders_: Optional[list['OrderResponse']] = None
    # orders1: Optional[list['OrderResponse']] = None
    # products: Optional[list['Products']] = None
    # wallets: Optional[list['Wallets']] = None
    # order_status_history: Optional[list['OrderStatusHistory']] = None
    # reviews: Optional[list['Reviews']] = None
    # wishlists: Optional[list['Wishlists']] = None


class ProfileSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: ProfileResponse


class ProfileFailed(BaseModel):
    status: Literal["failed"]
    message: Literal["Profile failed"]
