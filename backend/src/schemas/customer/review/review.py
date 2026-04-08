# schemas/schemas_customer/review/review.py
from pydantic import BaseModel
from typing import Optional, List, Literal
from datetime import datetime


class CreateReviewRequest(BaseModel):
    product_id: str
    order_id: Optional[str] = None
    rating: int  # 1-5
    title: Optional[str] = None
    comment: Optional[str] = None


class UpdateReviewRequest(BaseModel):
    rating: Optional[int] = None
    title: Optional[str] = None
    comment: Optional[str] = None


class ReviewResponse(BaseModel):
    id: str
    product_id: str
    user_id: str
    user_name: Optional[str] = None
    user_avatar: Optional[str] = None
    order_id: Optional[str] = None
    rating: int
    title: Optional[str] = None
    comment: Optional[str] = None
    images: Optional[List[str]] = None
    is_verified_purchase: Optional[bool] = None
    is_approved: Optional[bool] = None
    helpful_count: Optional[int] = None
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None


class ReviewListResponse(BaseModel):
    reviews: List[ReviewResponse]
    total: int
    average_rating: float
    rating_distribution: dict  # {1: count, 2: count, ...}


class ReviewSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: ReviewResponse


class ReviewListSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: ReviewListResponse


class ReviewFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
