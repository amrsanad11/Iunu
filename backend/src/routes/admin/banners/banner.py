"""Admin Banner Routes - Handle banner management"""

from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from models.postgresql.users import Users
from models.postgresql.banners import Banners
from core.dependencies import require_role
from databases_connection.postgres_db import get_db
from core.upload import save_image

router = APIRouter()


@router.get("/list")
async def list_banners(
    db: AsyncSession = Depends(get_db),
    current_user: Users = Depends(require_role("admin")),
):
    """List all banners"""
    result = await db.execute(select(Banners))
    banners = result.scalars().all()
    return {"banners": [{"id": banner.id, "name": banner.title} for banner in banners]}


@router.post("/create")
async def create_banner(
    name: str,
    image: UploadFile,
    link: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Create new banner"""
    banner = Banners(name=name, image=image, link=link)
    db.add(banner)
    await db.commit()
    await db.refresh(banner)
    return {
        "status": "success",
        "message": "Banner created",
        "id": banner.id,
        "name": banner.title,
    }


@router.delete("/delete/{banner_id}")
async def delete_banner(
    banner_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Delete banner"""
    result = await db.execute(select(Banners).where(Banners.id == banner_id))
    banner = result.scalar_one_or_none()
    if not banner:
        raise HTTPException(status_code=404, detail="Banner not found")
    await db.delete(banner)
    await db.commit()
    return {"detail": "Banner deleted successfully"}


@router.put("/update/{banner_id}")
async def update_banner(
    banner_id: str,
    name: str,
    image: UploadFile,
    link: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Update banner"""
    result = await db.execute(select(Banners).where(Banners.id == banner_id))
    banner = result.scalar_one_or_none()
    if not banner:
        raise HTTPException(status_code=404, detail="Banner not found")

    # Update image if provided
    image_url = None
    if image and image.filename:
        image_url = await save_image(image)
        banner.image_url = image_url

    banner.title = name
    banner.link_url = link
    await db.commit()
    await db.refresh(banner)
    return {"id": banner.id, "name": banner.title}


@router.get("/details/{banner_id}")
async def get_banner(
    banner_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Get banner by id"""
    result = await db.execute(select(Banners).where(Banners.id == banner_id))
    banner = result.scalar_one_or_none()
    if not banner:
        raise HTTPException(status_code=404, detail="Banner not found")
    return {
        "id": banner.id,
        "name": banner.title,
        "link": banner.link_url,
        "image": banner.image_url,
        "is_active": banner.is_active,
    }


@router.post("/activate/{banner_id}")
async def activate_banner(
    banner_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Activate banner"""
    result = await db.execute(select(Banners).where(Banners.id == banner_id))
    banner = result.scalar_one_or_none()
    if not banner:
        raise HTTPException(status_code=404, detail="Banner not found")
    banner.is_active = True
    await db.commit()
    return {"detail": "Banner activated successfully"}


@router.post("/deactivate/{banner_id}")
async def deactivate_banner(
    banner_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Deactivate banner"""
    result = await db.execute(select(Banners).where(Banners.id == banner_id))
    banner = result.scalar_one_or_none()
    if not banner:
        raise HTTPException(status_code=404, detail="Banner not found")
    banner.is_active = False
    await db.commit()
    return {"detail": "Banner deactivated successfully"}
