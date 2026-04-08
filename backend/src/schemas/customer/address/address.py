# schemas/schemas_customer/address/address.py
from pydantic import BaseModel
from typing import Optional, List, Literal
from datetime import datetime
import decimal
from uuid import UUID


class CreateAddressRequest(BaseModel):
    full_name: str
    phone: str
    street: str
    city: str
    country: str
    label: Optional[str] = "Home"  # Home, Work, etc. 
    state: Optional[str] = None
    postal_code: Optional[str] = None
    latitude: Optional[decimal.Decimal] = None
    longitude: Optional[decimal.Decimal] = None
    is_default: Optional[bool] = False
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None


class UpdateAddressRequest(BaseModel):
    full_name: Optional[str] = None
    phone: Optional[str] = None
    street: Optional[str] = None
    city: Optional[str] = None
    country: Optional[str] = None
    label: Optional[str] = "Home"
    state: Optional[str] = None
    postal_code: Optional[str] = None
    latitude: Optional[decimal.Decimal] = None
    longitude: Optional[decimal.Decimal] = None
    is_default: Optional[bool] = None


class AddressResponse(BaseModel):
    id: UUID
    user_id: UUID
    full_name: str
    phone: str
    street: str
    city: str
    country: str
    label: Optional[str] = "Home"
    state: Optional[str] = None
    postal_code: Optional[str] = None
    latitude: Optional[decimal.Decimal] = None
    longitude: Optional[decimal.Decimal] = None
    is_default: Optional[bool] = False
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None


class AddressListResponse(BaseModel):
    addresses: List[AddressResponse]
    total: int


class AddressSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: AddressResponse


class AddressListSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: AddressListResponse


class AddressFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
