"""Admin Category Routes - Handle category management"""

from typing import List
import json
import uuid

from fastapi import APIRouter, Depends, File, HTTPException, status, Form, UploadFile
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from models.postgresql.categories import Categories
from models.postgresql.users import Users
from core.dependencies import require_role
from databases_connection.postgres_db import get_db
from core.upload import save_image

router = APIRouter()


@router.get("/list")
async def list_categories(
    db: AsyncSession = Depends(get_db),
):
    """List all categories"""
    result = await db.execute(select(Categories))
    categories = result.scalars().all()
    return {
        "status": "success",
        "categories": [
            {
                "id": category.id,
                "name": category.name,
                "description": category.description,
                "image_url": category.image_url,
                "slug": category.slug,
                "created_at": category.created_at,
                "updated_at": category.updated_at,
                "parent_id": category.parent_id,
                "is_active": category.is_active,
                "icon": category.icon,
            }
            for category in categories
        ],
    }
 

@router.post("/create")
async def create_category(
    name: str = Form(...),
    description: str = Form(...),
    images: List[UploadFile] = File(...),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Create new category"""
    image_paths = []
    for image in images[:10]:  # max 10 images
        path = await save_image(image, resize=(800, 800))
        path = str(path).strip()
        if isinstance(path, list):
            path = path[0]
        image_paths.append(f"/{path}")

    category = Categories(
        name=name,
        description=description,
        image_url=json.dumps(image_paths, ensure_ascii=False),
        slug=name.lower().replace(" ", "-"),
    )
    db.add(category)
    await db.commit()
    await db.refresh(category)
    return {
        "status": "success",
        "message": "Category created successfully",
        "id": category.id,
        "name": category.name,
        "description": category.description,
        "image_url": category.image_url,
        "slug": category.slug,
    }


# Update category
@router.put("/update/{category_id}")
async def update_category(
    category_id: int,
    name: str = Form(...),
    description: str = Form(...),
    images: List[UploadFile] = File(...),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Update category"""
    image_paths = []
    for image in images[:10]:  # max 10 images
        path = await save_image(image, resize=(800, 800))
        path = str(path).strip()
        if isinstance(path, list):
            path = path[0]
        image_paths.append(f"/{path}")

    result = await db.execute(select(Categories).where(Categories.id == category_id))
    category = result.scalar_one_or_none()
    if not category:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Category not found"
        )

    category.name = name
    category.description = description
    category.image_url = json.dumps(image_paths, ensure_ascii=False)
    category.slug = name.lower().replace(" ", "-")

    db.add(category)
    await db.commit()
    await db.refresh(category)
    return {
        "status": "success",
        "message": "Category updated successfully",
        "id": category.id,
        "name": category.name,
        "description": category.description,
        "image_url": category.image_url,
        "slug": category.slug,
    }


@router.delete("/delete/{category_id}")
async def delete_category(
    category_id: uuid.UUID,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Delete category"""
    result = await db.execute(select(Categories).where(Categories.id == category_id))
    category = result.scalar_one_or_none()
    if not category:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Category not found"
        )

    await db.delete(category)
    await db.commit()
    return {
        "status": "success",
        "message": "Category deleted successfully"
    }


@router.get("/details/{category_id}")
async def get_category(
    category_id: int,
    db: AsyncSession = Depends(get_db),
):
    """Get category by ID"""
    result = await db.execute(select(Categories).where(Categories.id == category_id))
    category = result.scalar_one_or_none()
    if not category:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Category not found"
        )

    return {
        "status": "success",
        "id": category.id,
        "name": category.name,
        "description": category.description,
        "image_url": category.image_url,
        "slug": category.slug,
    }
