from pydantic import BaseModel
from typing import Optional, List, Literal
from datetime import datetime
import decimal


class BannerBase(BaseModel):
    title: str
    description: Optional[str] = None
    image_url: str
    link_url: Optional[str] = None
    type: Literal["home", "category", "product"]
    is_active: Optional[bool] = True
    order_index: Optional[int] = 0


class BannerCreate(BaseModel):
    title: str
    description: Optional[str] = None
    image_url: str
    link_url: Optional[str] = None
    type: Literal["home", "category", "product"]
    is_active: Optional[bool] = True
    order_index: Optional[int] = 0


class BannerUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    image_url: Optional[str] = None
    link_url: Optional[str] = None
    type: Optional[Literal["home", "category", "product"]] = None
    is_active: Optional[bool] = None
    order_index: Optional[int] = None


class BannerResponse(BaseModel):
    id: str
    title: str
    description: Optional[str] = None
    image_url: str
    link_url: Optional[str] = None
    type: Literal["home", "category", "product"]
    is_active: Optional[bool] = True
    order_index: Optional[int] = 0
    created_at: datetime
    updated_at: Optional[datetime] = None
