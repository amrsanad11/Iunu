from pydantic import BaseModel
from typing import Optional , List , Literal
import decimal 
from sqlalchemy.orm import relationship
import datetime


class Category(BaseModel):
    id: str
    name: str
    slug: Optional[str] = None
    description: Optional[str] = None
    image_url: Optional[str] = None
    parent_id: Optional[str] = None
    is_active: Optional[int] = None
    icon: Optional[str] = None
    sort_order: Optional[int] = None


class CategoryCreate(BaseModel):
    name: str
    slug: Optional[str] = None
    description: Optional[str] = None
    image_url: Optional[str] = None
    parent_id: Optional[str] = None
    is_active: Optional[int] = None
    icon: Optional[str] = None    
    sort_order: Optional[int] = None

class CategoryUpdate(BaseModel):
    name: Optional[str] = None
    slug: Optional[str] = None
    description: Optional[str] = None
    image_url: Optional[str] = None
    parent_id: Optional[str] = None
    is_active: Optional[int] = None
    icon: Optional[str] = None    
    sort_order: Optional[int] = None

class CategoryDelete(BaseModel):
    id: str


class CategoryResponseSuccess(BaseModel):
    status: Literal["success"]
    message: str
    data: Category