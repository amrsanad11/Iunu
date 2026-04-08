from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.product.get_products import (
    GetProductsSuccess,
    GetProductsFailed,
    GetProductsRequest,
    GetProductsResponse,
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.products import Products
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db
from typing import List, Optional
import json

router = APIRouter()


@router.get("/list")
async def get_products(
    page: int = 1,
    limit: int = 10,
    search: Optional[str] = None,
    category_id: Optional[str] = None,
    brand: Optional[str] = None,
    min_price: Optional[float] = None,
    max_price: Optional[float] = None,
    sort_by: Optional[str] = "created_at",
    sort_order: Optional[str] = "desc",
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(select(Products))
    products = result.scalars().all()
    total = len(products)
    products = products[(page - 1) * limit:page * limit]
    products = sorted(products, key=lambda x: getattr(
        x, sort_by), reverse=sort_order == "desc") #type: ignore
    if search:
        products = [product for product in products if search.lower()
                    in product.name.lower()]
    if category_id:
        products = [
            product for product in products if product.category_id == category_id]
    if brand:
        products = [
            product for product in products if product.brand == brand]
    if min_price:
        products = [
            product for product in products if product.price >= min_price]
    if max_price:
        products = [
            product for product in products if product.price <= max_price]
    # products = [product for product in products if product.is_active]
    # products = [product for product in products if product.is_available]
    # products = [product for product in products if product.is_deleted == False]

    return {
        "status": "success",
        "message": "Products successful",
        "data": products,
        "total": total,
    }


@router.get("/details/{product_id}")
async def get_product_details(product_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Products).filter(Products.id == product_id))
    product = result.scalar_one_or_none()
    if not product:
        return {
            "status": "failed",
            "message": "Product not found",
            "data": None,
        }
    return {
        "status": "success",
        "message": "Product successful",
        "data": product,
    }


@router.get("/reviews/{product_id}")
async def get_product_reviews(product_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Products).filter(Products.id == product_id))
    reviews = result.scalar_one_or_none()
    if not reviews:
        return {
            "status": "failed",
            "message": "Product not found",
            "data": None,
        }
    return {
        "status": "success",
        "message": "Product successful",
        "data": reviews,
    }


@router.get("/category/{category_id}")
async def get_products_by_category(category_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Products).filter(Products.category_id == category_id))
    products = result.scalars().all()
    return {
        "status": "success",
        "message": "Products successful",
        "data": products,
    }
