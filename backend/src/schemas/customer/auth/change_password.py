from pydantic import BaseModel
from typing import Literal


class ChangePasswordRequest(BaseModel):
    old_password: str
    new_password: str


class ChangePasswordSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str


class ChangePasswordFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
