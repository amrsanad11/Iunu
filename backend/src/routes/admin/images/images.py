"""Admin App Image Routes - Handle main app image management (single image)"""

from fastapi import APIRouter, Depends, HTTPException, Query, UploadFile, File, status , Form
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from models.postgresql.users import Users
from models.postgresql.appimages import AppImages
from core.dependencies import require_role
from databases_connection.postgres_db import get_db
from core.upload import save_image

from typing import Optional, List

router = APIRouter()


@router.get("/")
async def get_app_image(
    db: AsyncSession = Depends(get_db),
    current_user: Users = Depends(require_role("admin")),
):
    """Get the main app image"""
    result = await db.execute(select(AppImages).limit(1))
    app_image = result.scalar_one_or_none()
    
    if not app_image:
        return {"status": "success", "message": "No image found", "image": None}
    
    return {
        "status": "success",
        "id": str(app_image.id),
        "title": app_image.title,
        "image_url": app_image.image_url,
        "description": app_image.description,
        "alt_text": app_image.alt_text,
        "is_active": app_image.is_active,
        "created_at": app_image.created_at,
        "updated_at": app_image.updated_at,
    }


@router.post("/upload")
async def upload_app_image(
    title: Optional[str] = Form(None),
    image: UploadFile = File(...),
    description: Optional[str]  = Form(None ),
    alt_text: Optional[str]  = Form(None),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Upload or replace the main app image"""
    # Check if image already exists
    result = await db.execute(select(AppImages).limit(1))
    existing_image = result.scalar_one_or_none()
    
    # Save new image
    # print("FILE NAME:", image.filename)
    # print("CONTENT TYPE:", image.content_type)
    image_url = await save_image(image)
    
    if existing_image:
        # Update existing image
        existing_image.title = title if title is not None else existing_image.title
        existing_image.image_url = image_url
        existing_image.description = description if description is not None else existing_image.description
        existing_image.alt_text = alt_text if alt_text is not None else existing_image.alt_text
        existing_image.is_active = True
        await db.commit()
        await db.refresh(existing_image)
        
        return {
            "status": "success",
            "message": "App image updated successfully",
            "id": str(existing_image.id),
            "title": existing_image.title,
            "image_url": existing_image.image_url,
        }
    else:
        # Create new image
        app_image = AppImages(
            title=title if title is not None else "",
            image_url=image_url,
            description=description if description is not None else "",
            alt_text=alt_text if alt_text is not None else "",
            is_active=True,
        )
        db.add(app_image)
        await db.commit()
        await db.refresh(app_image)
        
        return {
            "status": "success",
            "message": "App image created successfully",
            "id": str(app_image.id),
            "title": app_image.title,
            "image_url": app_image.image_url,
        }


@router.put("/")
async def update_app_image(
    title: Optional[str] = Form(None),
    image: UploadFile = File(None),
    description: Optional[str] = Form(None),
    alt_text: Optional[str] = Form(None),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Update the main app image"""
    result = await db.execute(select(AppImages).limit(1))
    app_image = result.scalar_one_or_none()
    
    if not app_image:
        raise HTTPException(status_code=404, detail="No image found. Please upload one first.")
    
    # Update image file if provided
    if image and image.filename:
        image_url = await save_image(image)
        app_image.image_url = image_url
    
    if title is not None:
        app_image.title = title
    if description is not None:
        app_image.description = description
    if alt_text is not None:
        app_image.alt_text = alt_text
    
    await db.commit()
    await db.refresh(app_image)
    
    return {
        "status": "success",
        "message": "App image updated successfully",
        "id": str(app_image.id),
        "title": app_image.title,
        "image_url": app_image.image_url,
    }


@router.delete("/")
async def delete_app_image(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Delete the main app image"""
    result = await db.execute(select(AppImages).limit(1))
    app_image = result.scalar_one_or_none()
    
    if not app_image:
        raise HTTPException(status_code=404, detail="No image found to delete")
    
    await db.delete(app_image)
    await db.commit()
    
    return {"status": "success", "message": "App image deleted successfully"}

