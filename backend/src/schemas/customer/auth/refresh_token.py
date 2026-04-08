# schemas/schemas_customer/auth/refresh_token.py
from pydantic import BaseModel
from typing import Literal


class RefreshTokenRequest(BaseModel):
    refresh_token: str


class RefreshTokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class RefreshTokenSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: Literal["Token refreshed successfully"] = "Token refreshed successfully"
    data: RefreshTokenResponse


class RefreshTokenFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
