from pydantic import BaseModel, EmailStr
from typing import Optional, Literal


class VerifyOTPRequest(BaseModel):
    phone: Optional[str] = None
    email: Optional[EmailStr] = None
    otp_code: str


class VerifyOTPResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    user_id: str
    is_verified: bool


class VerifyOTPSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: VerifyOTPResponse


class VerifyOTPFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
