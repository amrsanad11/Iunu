from pydantic import BaseModel
from typing import Optional
from enum import Enum
from datetime import datetime
from pydantic import EmailStr
from typing import Literal


class RoleEnum(str, Enum):
    customer = "customer"
    admin = "admin"
    super_admin = "super_admin"


class RegisterRequest(BaseModel):
    full_name: str
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    password: str
    role: Optional[RoleEnum] = RoleEnum.customer
    


class RegisterResponse(BaseModel):
    id: str
    full_name: str
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    role: str
    avatar_url: Optional[str] = None
    is_active: bool
    created_at: datetime
    access_token: Optional[str] = None
    refresh_token: Optional[str] = None


class RegisterSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: Literal["Register successful"] = "Register successful"
    data: RegisterResponse


class RegisterFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: Literal["Register failed"] = "Register failed"
