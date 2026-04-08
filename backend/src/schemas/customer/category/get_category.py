from pydantic import BaseModel
from typing import Optional
from typing import Literal, List
import decimal
from sqlalchemy.orm import relationship
import datetime
from models.category import Categories
from models.user import Users
from models.reviews import Reviews
from models.wishlist import Wishlists
from models.product import Products


# from models.store import Stores


class GetCategoryRequest(BaseModel):
    category_id: Optional[int] = None
    page: Optional[int] = None
    limit: Optional[int] = None
    sort_by: Optional[str] = None
    sort_order: Optional[str] = None
    search: Optional[str] = None
    is_new: Optional[bool] = None
    is_on_sale: Optional[bool] = None
    is_featured: Optional[bool] = None


class GetCategoryResponse(BaseModel):
    id: str
    name: str
    slug: str
    parent_id: Optional[str]
    description: Optional[str]
    image_url: Optional[str]
    icon: Optional[str]
    sort_order: Optional[int]
    is_active: Optional[int]
    # created_at: Optional[datetime.datetime]
    # updated_at: Optional[datetime.datetime]

    


class GetCategoriesSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: Literal["Category successful"] = "Category successful"
    data: List[GetCategoryResponse]


class GetCategorySuccess(BaseModel):
    status: Literal["success"] = "success"
    message: Literal["Category successful"] = "Category successful"
    data: GetCategoryResponse


class GetCategoryFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: Literal["Category failed"] = "Category failed"


class GetCategoriesResponse(BaseModel):
    _categories: List[GetCategoryResponse]