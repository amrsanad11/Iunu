# apps/plaza_admin/review/reviews.py
from fastapi import APIRouter, Depends, status, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from models.postgresql.reviews import Reviews
from core.dependencies import require_role
from databases_connection.postgres_db import get_db
from typing import Optional

router = APIRouter()


@router.get('/list')
async def list_all_reviews(
    approved: Optional[int] = None,
    product_id: Optional[str] = None,
    page: int = 1,
    limit: int = 20,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db)
):
    """List all reviews"""
    query = select(Reviews).order_by(Reviews.created_at.desc())
    if approved is not None:
        query = query.filter(Reviews.is_approved == approved)
    if product_id:
        query = query.filter(Reviews.product_id == product_id)
    if page:
        query = query.offset((page - 1) * limit).limit(limit)

    result = await db.execute(query)
    reviews = result.scalars().all()

    return {
        "status": "success",
        "data": {
            "reviews": [
                {
                    "id": r.id,
                    "product_id": r.product_id,
                    "user_id": r.user_id,
                    "rating": r.rating,
                    "title": r.title,
                    "comment": r.comment,
                    "is_approved": r.is_approved,
                    "created_at": r.created_at
                } for r in reviews
            ],
            "total": len(reviews)
        }
    }


@router.post('/approve/{review_id}')
async def approve_review(
    review_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db)
):
    """Approve review"""
    result = await db.execute(select(Reviews).filter(Reviews.id == review_id))
    review = result.scalar_one_or_none()
    if not review:
        raise HTTPException(status_code=404, detail="Review not found")

    review.is_approved = True
    await db.commit()
    return {"status": "success", "message": "Review approved"}


@router.post('/reject/{review_id}')
async def reject_review(
    review_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db)
):
    """Reject review"""
    result = await db.execute(select(Reviews).filter(Reviews.id == review_id))
    review = result.scalar_one_or_none()
    if not review:
        raise HTTPException(status_code=404, detail="Review not found")

    review.is_approved = False
    await db.commit()
    return {"status": "success", "message": "Review rejected"}


@router.delete('/delete/{review_id}')
async def delete_review(
    review_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db)
):
    """Delete review"""
    result = await db.execute(select(Reviews).filter(Reviews.id == review_id))
    review = result.scalar_one_or_none()
    if not review:
        raise HTTPException(status_code=404, detail="Review not found")

    await db.delete(review)
    await db.commit()
    return {"status": "success", "message": "Review deleted"}
