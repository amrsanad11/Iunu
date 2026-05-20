"""Customer App Image Routes - Handle viewing the main app image"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from models.postgresql.appimages import AppImages
from databases_connection.postgres_db import get_db

router = APIRouter()


@router.get("/")
async def get_app_image(
    db: AsyncSession = Depends(get_db),
):
    """Get the main app image"""
    result = await db.execute(
        select(AppImages).where(AppImages.is_active == True).limit(1)
    )
    image = result.scalar_one_or_none()

    if not image:
        return {
            "status": "success",
            "message": "No image found",
            "image": None
        }

    return {
        "status": "success",
        "image": {
            "id": str(image.id),
            "title": image.title,
            "image_url": image.image_url,
            "description": image.description,
            "alt_text": image.alt_text,
        }
    }

