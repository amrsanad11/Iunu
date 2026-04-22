from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.category.get_category import (
    GetCategorySuccess,
    GetCategoryFailed,
    GetCategoryRequest,
    GetCategoryResponse,
    GetCategoriesSuccess,
    GetCategoriesResponse,
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.categories import Categories
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db
from typing import List
import json
from pydantic import model_validator
from models.postgresql.products import Products

router = APIRouter()


@router.get("/list" )
async def get_categories(db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Categories))
    categories = result.scalars().all()
    return {
        "status": "success",
        "message": "Categories successful",
        "data": [
            {
                "id": category.id,
                "name": category.name,
                "slug": category.slug,
                "created_at": category.created_at,
                "updated_at": category.updated_at,
                "parent_id": category.parent_id,
                "description": category.description,
                "image_url": category.image_url,
                "icon": category.icon,
                "sort_order": category.sort_order,
                "is_active": category.is_active,
             } for category in categories
        ],
    }

 

@router.get("/details/{category_id}", response_model=GetCategorySuccess)
async def get_category_details(category_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Categories).filter(Categories.id == category_id))
    category = result.scalar_one_or_none()
    if not category:
        return GetCategoryFailed(
            # status="failed",
            # message="Category not found",
            # data=None,
        )
    return GetCategorySuccess(
        status="success",
        message="Category successful",
        data=GetCategoryResponse.model_validate(category),
    )


@router.get('/products/{category_id}', response_model=GetCategorySuccess)
async def get_category_products(
        category_id: str,
        db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Categories).filter(Categories.id == category_id))
    category = result.scalar_one_or_none()
    
    result_products = await db.execute(select(Products).filter(
        Products.category_id == category_id,
        # Products.stock > 0,
        # Products.is_active == True,
        # Products.is_deleted == False,
    ))
    products = result_products.scalars().all()

    if not category:
        return GetCategoryFailed(
                # status="failed",
                # message="Category not found"
        )
    if not products:
        return GetCategoryFailed(
                # status="failed",
                # message="Products not found",
                # data=None,
        )

    return {
        "status": "success",
        "message": "Category successful",
        "data": {"category": GetCategoryResponse.model_validate(category),
                 "products": [GetCategoryResponse.model_validate(product) for product in products]},
    }
