from pydantic import BaseModel, Field, field_validator
from typing import Optional, List, Literal
from datetime import datetime
from decimal import Decimal


# ============= Request Schemas =============

class PayoutRequestRequest(BaseModel):
    """Schema for requesting a payout"""
    amount: Decimal = Field(..., gt=0, description="Payout amount")
    bank_name: Optional[str] = Field(
        None, max_length=255, description="Bank name")
    account_number: Optional[str] = Field(
        None, max_length=100, description="Account number")
    account_holder_name: Optional[str] = Field(
        None, max_length=255, description="Account holder name")
    iban: Optional[str] = Field(None, max_length=50, description="IBAN")
    swift_code: Optional[str] = Field(
        None, max_length=20, description="SWIFT/BIC code")
    notes: Optional[str] = Field(
        None, max_length=500, description="Additional notes")

    @field_validator('amount')
    @classmethod
    def validate_amount(cls, v):
        if v <= 0:
            raise ValueError('Amount must be greater than 0')
        if v < 100:  # Minimum payout amount
            raise ValueError('Minimum payout amount is 100 SAR')
        return v


class PayoutFilterRequest(BaseModel):
    """Schema for filtering payout history"""
    status: Optional[Literal["pending", "processing",
                             "completed", "failed", "cancelled"]] = None
    date_from: Optional[datetime] = Field(None, description="Filter from date")
    date_to: Optional[datetime] = Field(None, description="Filter to date")
    page: int = Field(1, ge=1, description="Page number")
    limit: int = Field(20, ge=1, le=100, description="Items per page")
    sort_by: Optional[Literal["created_at", "amount", "status"]] = "created_at"
    sort_order: Optional[Literal["asc", "desc"]] = "desc"


# ============= Response Schemas =============

class PayoutBalanceResponse(BaseModel):
    """Schema for payout balance response"""
    status: Literal["success"]
    message: str
    data: dict


class PayoutHistoryItem(BaseModel):
    """Schema for individual payout record"""
    id: str
    order_number: Optional[str]
    amount: Decimal
    status: str
    payout_date: Optional[datetime]
    created_at: datetime

    class Config:
        from_attributes = True


class PayoutHistoryResponse(BaseModel):
    """Schema for payout history response"""
    status: Literal["success"]
    message: str
    data: dict


class PayoutRequestResponse(BaseModel):
    """Schema for payout request response"""
    status: Literal["success"]
    message: str
    data: dict


class PayoutStatsResponse(BaseModel):
    """Schema for payout statistics"""
    status: Literal["success"]
    message: str
    data: dict
