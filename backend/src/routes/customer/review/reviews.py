# apps/plaza_customer/review/reviews.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.review.review import (
    CreateReviewRequest,
    UpdateReviewRequest,
    ReviewSuccess,
    ReviewListSuccess,
    ReviewResponse,
    ReviewListResponse
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from models.postgresql.products import Products
from models.postgresql.reviews import Reviews
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db
import uuid

router = APIRouter()


@router.post("/create", response_model=ReviewSuccess)
async def create_review(
    data: CreateReviewRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Create product review"""
    # Check if product exists
    result = await db.execute(select(Products).filter(Products.id == data.product_id))
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Product not found"
        )

    # Check if already reviewed
    result = await db.execute(select(Reviews).filter(
        Reviews.user_id == current_user.id,
        Reviews.product_id == data.product_id
    ))
    existing = result.scalar_one_or_none()

    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You have already reviewed this product"
        )

    review = Reviews(
        id=str(uuid.uuid4()),
        user_id=current_user.id,
        product_id=data.product_id,
        order_id=data.order_id,
        rating=data.rating,
        title=data.title,
        comment=data.comment,
        is_approved=False  # Requires admin approval
    )

    db.add(review)
    await db.commit()
    await db.refresh(review)

    return ReviewSuccess(
        message="Review submitted successfully. It will be visible after approval.",
        data=ReviewResponse(
            id=review.id,
            product_id=review.product_id,
            user_id=review.user_id,
            user_name=current_user.full_name,
            user_avatar=current_user.avatar_url,
            order_id=review.order_id,
            rating=review.rating,
            title=review.title,
            comment=review.comment,
            is_verified_purchase=review.order_id is not None,
            is_approved=review.is_approved,
            helpful_count=0,
            created_at=review.created_at
        )
    )


@router.put("/update/{review_id}", response_model=ReviewSuccess)
async def update_review(
    review_id: str,
    data: UpdateReviewRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Update review"""
    result = await db.execute(select(Reviews).filter(
        Reviews.id == review_id,
        Reviews.user_id == current_user.id
    ))
    review = result.scalar_one_or_none()

    if not review:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Review not found"
        )

    if data.rating:
        review.rating = data.rating
    if data.title:
        review.title = data.title
    if data.comment:
        review.comment = data.comment

    review.is_approved = False  # Requires re-approval

    await db.commit()
    await db.refresh(review)

    return ReviewSuccess(
        message="Review updated successfully",
        data=ReviewResponse(
            id=review.id,
            product_id=review.product_id,
            user_id=review.user_id,
            user_name=current_user.full_name,
            user_avatar=current_user.avatar_url,
            order_id=review.order_id,
            rating=review.rating,
            title=review.title,
            comment=review.comment,
            is_verified_purchase=review.order_id is not None,
            is_approved=review.is_approved,
            helpful_count=review.helpful_count or 0,
            created_at=review.created_at,
            updated_at=review.updated_at
        )
    )


@router.delete("/delete/{review_id}")
async def delete_review(
    review_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Delete review"""
    result = await db.execute(select(Reviews).filter(
        Reviews.id == review_id,
        Reviews.user_id == current_user.id
    ))
    review = result.scalar_one_or_none()

    if not review:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Review not found"
        )

    await db.delete(review)
    await db.commit()

    return {"status": "success", "message": "Review deleted successfully"}


@router.get("/product/{product_id}", response_model=ReviewListSuccess)
async def get_product_reviews(
    product_id: str,
    db: AsyncSession = Depends(get_db)
):
    """Get product reviews"""
    result = await db.execute(select(Reviews).filter(
        Reviews.product_id == product_id,
        Reviews.is_approved == True
    ))
    reviews = result.scalars().all()

    reviews_response = []
    total_rating = 0
    rating_dist = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}

    for review in reviews:
        result = await db.execute(select(Users).filter(Users.id == review.user_id))
        user = result.scalar_one_or_none()
        reviews_response.append(ReviewResponse(
            id=review.id,
            product_id=review.product_id,
            user_id=review.user_id,
            user_name=user.full_name if user else "Anonymous",
            user_avatar=user.avatar_url if user else None,
            order_id=review.order_id,
            rating=review.rating,
            title=review.title,
            comment=review.comment,
            is_verified_purchase=review.order_id is not None,
            is_approved=review.is_approved,
            helpful_count=review.helpful_count or 0,
            created_at=review.created_at
        ))
        total_rating += review.rating
        rating_dist[review.rating] += 1

    avg_rating = total_rating / len(reviews) if reviews else 0

    return ReviewListSuccess(
        message="Reviews retrieved successfully",
        data=ReviewListResponse(
            reviews=reviews_response,
            total=len(reviews_response),
            average_rating=avg_rating,
            rating_distribution=rating_dist
        )
    )


@router.post("/helpful/{review_id}")
async def mark_helpful(
    review_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Mark review as helpful"""
    result = await db.execute(select(Reviews).filter(Reviews.id == review_id))
    review = result.scalar_one_or_none()

    if not review:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Review not found"
        )

    review.helpful_count = (review.helpful_count or 0) + 1
    await db.commit()

    return {"status": "success", "message": "Review marked as helpful"}
