# apps/plaza_common/banner/banners.py
from fastapi import APIRouter, Depends, HTTPException 
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.banners import Banners
from databases_connection.postgres_db import get_db
from schemas.customer.banner.banners import BannerCreate, BannerUpdate

router = APIRouter()


@router.get("/list")
async def list_banners(db: AsyncSession = Depends(get_db)):
    """List all active banners (public endpoint)"""
    result = await db.execute(
        select(Banners)
        .filter(Banners.is_active == True)
        .order_by(Banners.order_index)
    )
    banners = result.scalars().all()

    return {
        "status": "success",
        "data": {
            "banners": [
                {
                    "id": b.id,
                    "title": b.title,
                    "image_url": b.image_url,
                    "link_url": b.link_url,
                    "type": b.type,
                    "order_index": b.order_index,
                }
                for b in banners
            ],
            "total": len(banners),
        },
    }


@router.get("/type/{banner_type}")
async def get_banners_by_type(banner_type: str, db: AsyncSession = Depends(get_db)):
    """Get banners by type (home, category, product)"""
    result = await db.execute(
        select(Banners)
        .filter(Banners.type == banner_type, Banners.is_active == True)
        .order_by(Banners.order_index)
    )
    banners = result.scalars().all()

    return {
        "status": "success",
        "data": {
            "banners": [
                {
                    "id": b.id,
                    "title": b.title,
                    "image_url": b.image_url,
                    "link_url": b.link_url,
                    "type": b.type,
                }
                for b in banners
            ],
            "total": len(banners),
        },
    }


@router.get("/details/{banner_id}")
async def get_banner(banner_id: str, db: AsyncSession = Depends(get_db)):
    """Get banner details"""
    from fastapi import HTTPException

    result = await db.execute(select(Banners).filter(Banners.id == banner_id))
    banner = result.scalar_one_or_none()

    if not banner:
        raise HTTPException(status_code=404, detail="Banner not found")

    return {
        "status": "success",
        "data": {
            "id": banner.id,
            "title": banner.title,
            "description": banner.description,
            "image_url": banner.image_url,
            "link_url": banner.link_url,
            "type": banner.type,
            "is_active": banner.is_active,
        },
    }


@router.post("/create")
async def create_banner(banner: BannerCreate, db: AsyncSession = Depends(get_db)):
    """Create a new banner"""
    new_banner = Banners(
        title=banner.title,
        description=banner.description,
        image_url=banner.image_url,
        link_url=banner.link_url,
        type=banner.type,
        is_active=banner.is_active,
    )
    db.add(new_banner)
    await db.commit()
    return {
        "status": "success",
        "data": {
            "id": new_banner.id,
            "title": new_banner.title,
            "description": new_banner.description,
            "image_url": new_banner.image_url,
            "link_url": new_banner.link_url,
            "type": new_banner.type,
            "is_active": new_banner.is_active,
        },
    }


@router.put("/update/{banner_id}")
async def update_banner(
    banner_id: str, banner: BannerUpdate, db: AsyncSession = Depends(get_db)
):
    """Update a banner"""
    result = await db.execute(select(Banners).filter(Banners.id == banner_id))
    existing_banner = result.scalar_one_or_none()

    if not existing_banner:
        raise HTTPException(status_code=404, detail="Banner not found")

    if banner.title is not None:
        existing_banner.title = banner.title
    if banner.description is not None:
        existing_banner.description = banner.description
    if banner.image_url is not None:
        existing_banner.image_url = banner.image_url
    if banner.link_url is not None:
        existing_banner.link_url = banner.link_url
    if banner.type is not None:
        existing_banner.type = banner.type
    if banner.is_active is not None:
        existing_banner.is_active = banner.is_active
    await db.commit()
    return {
        "status": "success",
        "data": {
            # "id": existing_banner.id,
            "title": existing_banner.title,
            "description": existing_banner.description,
            "image_url": existing_banner.image_url,
            "link_url": existing_banner.link_url,
            "type": existing_banner.type,
            "is_active": existing_banner.is_active,
        },
    }


@router.delete("/delete/{banner_id}")
async def delete_banner(banner_id: str, db: AsyncSession = Depends(get_db)):
    """Delete a banner"""
    result = await db.execute(select(Banners).filter(Banners.id == banner_id))
    banner = result.scalar_one_or_none()

    if not banner:
        raise HTTPException(status_code=404, detail="Banner not found")

    await db.delete(banner)
    await db.commit()
    return {
        "status": "success",
        "data": {
            "id": banner.id,
            "title": banner.title,
            "description": banner.description,
            "image_url": banner.image_url,
            "link_url": banner.link_url,
            "type": banner.type,
            "is_active": banner.is_active,
        },
    }
