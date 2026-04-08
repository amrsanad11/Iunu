from pydantic import BaseModel, EmailStr
from typing import Optional, Literal


class LoginRequest(BaseModel):
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    password: str


class LoginResponse(BaseModel):
    access_token: Optional[str] = None
    refresh_token: Optional[str] = None
    token_type: Optional[str] = None
    user_id: Optional[str] = None
    full_name: Optional[str] = None
    phone: Optional[str] = None
    email: Optional[EmailStr] = None
    is_active: Optional[bool] = None
    role: Optional[str] = None
    avatar_url: Optional[str] = None


class LoginSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: LoginResponse


class LoginFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
