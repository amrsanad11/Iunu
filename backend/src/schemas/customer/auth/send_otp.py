from pydantic import BaseModel, EmailStr
from typing import Optional, Literal


class SendOTPRequest(BaseModel):
    phone: Optional[str] = None
    email: Optional[EmailStr] = None


class SendOTPSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str


class SendOTPFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
