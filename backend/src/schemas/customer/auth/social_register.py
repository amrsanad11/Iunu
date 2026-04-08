from pydantic import BaseModel, EmailStr
from typing import Optional, Literal
from enum import Enum
from datetime import datetime


class RoleEnum(str, Enum):
    customer = "customer"
    seller = "seller"
    delivery = "delivery"
    admin = "admin"
    super_admin = "super_admin"


class SocialRegisterRequest(BaseModel):
    full_name: str
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    role: Optional[RoleEnum] = RoleEnum.customer
    avatar_url: Optional[str] = None  # URL string, not UploadFile


class SocialRegisterResponse(BaseModel):
    id: str
    full_name: str
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    role: RoleEnum = RoleEnum.customer
    avatar_url: Optional[str] = None
    created_at: datetime


class SocialRegisterSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: Literal["Social Register successful"] = "Social Register successful"
    data: SocialRegisterResponse


class SocialRegisterFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
