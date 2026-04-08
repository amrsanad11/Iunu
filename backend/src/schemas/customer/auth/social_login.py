# schemas/schemas_customer/auth/social_login.py
from pydantic import BaseModel, EmailStr
from typing import Optional, Literal
from enum import Enum


class SocialProvider(str, Enum):
    google = "google"
    apple = "apple"
    facebook = "facebook"


class SocialLoginRequest(BaseModel):
    provider: SocialProvider
    provider_id: str
    provider_token: str
    email: Optional[EmailStr] = None
    full_name: Optional[str] = None
    avatar_url: Optional[str] = None


class SocialLoginResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    user_id: str
    full_name: str
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    role: str
    avatar_url: Optional[str] = None
    is_new_user: bool


class SocialLoginSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: SocialLoginResponse


class SocialLoginFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
