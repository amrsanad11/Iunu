from pydantic import BaseModel, EmailStr
from typing import Literal


class RequestPasswordResetRequest(BaseModel):
    email: EmailStr


class ResetPasswordRequest(BaseModel):
    token: str
    new_password: str


class PasswordResetSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str


class PasswordResetFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
