from fastapi import APIRouter, Depends, status, HTTPException
from schemas.schemas_customer.product.get_products import (
    GetProductsSuccess,
    GetProductsFailed,
    GetProductsRequest,
    GetProductsResponse,
)
from sqlalchemy.orm import Session
from models.product import Products
from core.dependencies import get_current_active_user
from database import get_db
from typing import List, Optional
import json

router = APIRouter()


@router.get("/list")
def get_products(
    db: Session = Depends(get_db),
    page: int = 1,
    limit: int = 10,
    search: Optional[str] = None,
    category_id: Optional[str] = None,
    brand_id: Optional[str] = None,
    min_price: Optional[float] = None,
    max_price: Optional[float] = None,
    sort_by: Optional[str] = "created_at",
    sort_order: Optional[str] = "desc",
):
    products = db.query(Products).all()
    total = len(products)
    products = products[(page - 1) * limit:page * limit]
    products = sorted(products, key=lambda x: getattr(
        x, sort_by), reverse=sort_order == "desc")
    if search:
        products = [product for product in products if search.lower()
                    in product.name.lower()]
    if category_id:
        products = [
            product for product in products if product.category_id == category_id]
    if brand_id:
        products = [
            product for product in products if product.brand_id == brand_id]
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
def get_product_details(product_id: str, db: Session = Depends(get_db)):
    product = db.query(Products).filter(Products.id == product_id).first()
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
def get_product_reviews(product_id: str, db: Session = Depends(get_db)):
    reviews = db.query(Products).filter(Products.id == product_id).first()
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
def get_products_by_category(category_id: str, db: Session = Depends(get_db)):
    products = db.query(Products).filter(
        Products.category_id == category_id).all()
    return {
        "status": "success",
        "message": "Products successful",
        "data": products,
    }
