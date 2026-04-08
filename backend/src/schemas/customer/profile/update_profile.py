from pydantic import BaseModel
from typing import Optional
from datetime import datetime
from pydantic import EmailStr
from typing import Literal
import uuid


class UpdateProfileRequest(BaseModel):
    # user_id: uuid.UUID
    phone_number: Optional[str] = None
    email: Optional[EmailStr] = None
    # username : Optional[str] = None
    full_name: Optional[str] = None
    # avatar_url: Optional[str] = None


class UpdateProfileResponse(BaseModel):
    phone_number: Optional[str] = None
    email: Optional[EmailStr] = None
    full_name: Optional[str] = None
    avatar_url: Optional[str] = None
    created_at: datetime
    updated_at: Optional[datetime] = None
    user_id: Optional[str] = None
    # username : Optional[str] = None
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
    # addresses: Optional[list['Addresses']] = None
    # carts: Optional[list['Carts']] = None
    # notifications: Optional[list['Notifications']] = None
    # orders: Optional[list['Orders']] = None
    # orders_: Optional[list['Orders']] = None
    # orders1: Optional[list['Orders']] = None
    # products: Optional[list['Products']] = None
    # wallets: Optional[list['Wallets']] = None
    # order_status_history: Optional[list['OrderStatusHistory']] = None
    # reviews: Optional[list['Reviews']] = None
    # wishlists: Optional[list['Wishlists']] = None


class UpdateProfileSuccess(BaseModel):
    status: Literal["success"]
    message: Literal["Profile updated successfully"]
    data: UpdateProfileResponse

class UpdateProfileFailed(BaseModel):
    status: Literal["failed"]
    message: Literal["Profile failed"]