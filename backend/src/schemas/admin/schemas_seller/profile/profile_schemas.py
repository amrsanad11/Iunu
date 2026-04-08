from pydantic import BaseModel, Field, EmailStr, field_validator
from typing import Optional, Literal
from datetime import datetime
import re


# ============= Request Schemas =============

class UpdateProfileRequest(BaseModel):
    """Schema for updating seller profile"""
    full_name: Optional[str] = Field(
        None, min_length=2, max_length=255, description="Full name")
    email: Optional[EmailStr] = Field(None, description="Email address")
    phone: Optional[str] = Field(
        None, min_length=10, max_length=20, description="Phone number")

    @field_validator('phone')
    @classmethod
    def validate_phone(cls, v):
        if v is not None:
            # Remove spaces and dashes
            phone = re.sub(r'[\s\-]', '', v)
            if not phone.isdigit():
                raise ValueError('Phone number must contain only digits')
            if len(phone) < 10:
                raise ValueError('Phone number must be at least 10 digits')
        return v


class ChangePasswordRequest(BaseModel):
    """Schema for changing password"""
    current_password: str = Field(..., min_length=8,
                                  description="Current password")
    new_password: str = Field(..., min_length=8, description="New password")
    confirm_password: str = Field(..., min_length=8,
                                  description="Confirm new password")

    @field_validator('confirm_password')
    @classmethod
    def passwords_match(cls, v, values):
        if 'new_password' in values and v != values['new_password']:
            raise ValueError('Passwords do not match')
        return v

    @field_validator('new_password')
    @classmethod
    def password_strength(cls, v):
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        if not any(char.isdigit() for char in v):
            raise ValueError('Password must contain at least one digit')
        if not any(char.isupper() for char in v):
            raise ValueError(
                'Password must contain at least one uppercase letter')
        if not any(char.islower() for char in v):
            raise ValueError(
                'Password must contain at least one lowercase letter')
        return v


class UpdateBankDetailsRequest(BaseModel):
    """Schema for updating bank details"""
    bank_name: str = Field(..., min_length=2,
                           max_length=255, description="Bank name")
    account_number: str = Field(..., min_length=5,
                                max_length=100, description="Account number")
    account_holder_name: str = Field(..., min_length=2,
                                     max_length=255, description="Account holder name")
    iban: Optional[str] = Field(None, max_length=50, description="IBAN")
    swift_code: Optional[str] = Field(
        None, max_length=20, description="SWIFT/BIC code")


# ============= Response Schemas =============

class ProfileResponse(BaseModel):
    """Schema for seller profile response"""
    status: Literal["success"]
    message: str
    data: dict


class ProfileUpdateResponse(BaseModel):
    """Schema for profile update response"""
    status: Literal["success"]
    message: str
    data: dict


class AvatarUploadResponse(BaseModel):
    """Schema for avatar upload response"""
    status: Literal["success"]
    message: str
    data: dict


class PasswordChangeResponse(BaseModel):
    """Schema for password change response"""
    status: Literal["success"]
    message: str


class BankDetailsResponse(BaseModel):
    """Schema for bank details response"""
    status: Literal["success"]
    message: str
    data: dict
