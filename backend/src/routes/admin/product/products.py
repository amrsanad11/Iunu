"""Admin Product Routes - Handle product management"""

from typing import Optional, List
from decimal import Decimal

from fastapi import APIRouter, Depends, HTTPException, Query, Form, File, UploadFile , status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import delete, select, func, or_, desc, asc

from models.postgresql.users import Users
from models.postgresql.products import Products
from models.postgresql.wishlists import Wishlists as Wishlist
from core.dependencies import require_role
from databases_connection.postgres_db import get_db
from core.upload import save_image
from schemas.admin.schemas_seller.product.product_schemas import (
    ProductFilterRequest,
    BulkUpdateStatusRequest,
    ProductListResponse,
    ProductStatsResponse,
    ProductStatusResponse,
    ProductCreateResponse,
)

import uuid
import json


router = APIRouter()


@router.get("/list")
async def list_all_products(
    status_filter: Optional[str] = None,
    category_id: Optional[str] = None,
    # seller_id: Optional[str] = None,
    brand: Optional[str] = None,
    page: int = 1,
    limit: int = 20,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """List all products"""
    query = select(Products)
    if status_filter:
        query = query.filter(Products.status == status_filter)
    if category_id:
        query = query.filter(Products.category_id == category_id)
    # if seller_id:
    #     query = query.filter(Products.seller_id == seller_id)
    if brand:
        query = query.filter(Products.brand == brand)
    if page:
        query = query.offset((page - 1) * limit).limit(limit)

    result = await db.execute(query)
    products = result.scalars().all()

    return {
        "status": "success",
        "data": {
            "products": [
                {
                    "id": p.id,
                    "name": p.name,
                    "slug": p.slug,
                    "seller_id": p.seller_id,
                    "price": p.price,
                    "created_at": p.created_at,
                    "description": p.description,
                    "short_description": p.short_description,
                    "compare_at_price": p.compare_at_price,
                    # "cost_price": p.cost_price,
                    "sku": p.sku,
                    "barcode": p.barcode,
                    "quantity": p.quantity,
                    # "low_stock_threshold": p.low_stock_threshold,
                    "category_id": p.category_id,
                    "brand": p.brand,
                    "tags": p.tags,
                    "images": p.images,
                    "video_url": p.video_url,
                    "status": p.status,
                    "is_featured": p.is_featured,
                    "weight": p.weight,
                    "updated_at": p.updated_at,
                }
                for p in products
            ],
            "total": len(products),
        },
    }


@router.post("/approve/{product_id}")
async def approve_product(
    product_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Approve product"""
    result = await db.execute(select(Products).filter(Products.id == product_id))
    product = result.scalar_one_or_none()

    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    product.status = "active"
    await db.commit()
    return {"status": "success", "message": "Product approved"}


@router.post("/reject/{product_id}")
async def reject_product(
    product_id: str,
    reason: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Reject product"""
    result = await db.execute(select(Products).filter(Products.id == product_id))
    product = result.scalar_one_or_none()

    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    product.status = "rejected"
    await db.commit()
    return {"status": "success", "message": "Product rejected"}


@router.delete("/delete/{product_id}")
async def delete_product_(
    product_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Delete product"""
    result = await db.execute(select(Products).filter(Products.id == product_id))
    product = result.scalar_one_or_none()

    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    await db.delete(product)
    await db.commit()
    return {"status": "success", "message": "Product deleted"}


@router.post("/feature/{product_id}")
async def feature_product(
    product_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Feature product by marking as featured"""
    result = await db.execute(select(Products).filter(Products.id == product_id))
    product = result.scalar_one_or_none()

    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    product.is_featured = True
    await db.commit()
    return {"status": "success", "message": "Product featured"}


@router.get("/list/all", response_model=ProductListResponse)
async def list_all_admin_products(
    search: Optional[str] = Query(None),
    category_id: Optional[str] = Query(None),
    status_filter: Optional[str] = Query(None, alias="status"),
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    sort_by: str = Query("created_at"),
    sort_order: str = Query("desc"),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """List all products (admin view) with filtering and pagination"""
    query = select(Products)

    # Apply filters
    if search:
        query = query.filter(
            or_(
                Products.name.ilike(f"%{search}%"),
                Products.description.ilike(f"%{search}%"),
                # Products.sku.ilike(f"%{search}%"),
            )
        )

    if category_id:
        query = query.filter(Products.category_id == category_id)

    # if status_filter:
    #     query = query.filter(Products.status == status_filter)

    # Get total count
    count_query = select(func.count()).select_from(query.subquery())
    total = (await db.execute(count_query)).scalar() or 0

    # Apply sorting
    if sort_by == "name":
        order_col = Products.name
    elif sort_by == "price":
        order_col = Products.price
    elif sort_by == "stock":
        order_col = Products.quantity
    # elif sort_by == "sales_count":
    #     order_col = Products.sales_count
    else:
        order_col = Products.created_at

    if sort_order == "asc":
        query = query.order_by(asc(order_col))
    else:
        query = query.order_by(desc(order_col))

    # Apply pagination
    offset = (page - 1) * limit
    result = await db.execute(query.offset(offset).limit(limit))
    products = result.scalars().all()

    return {
        "status": "success",
        "message": "Products retrieved successfully",
        "data": {
            "products": [
                {
                    "id": p.id,
                    "name": p.name,
                    "slug": p.slug,
                    "price": float(p.price),
                    "quantity": p.quantity,
                    # "status": p.status,
                    "images": p.images.split(",") if p.images else [],
                    # "sales_count": p.sales_count or 0,
                    # "rating_average": (
                    #     float(p.rating_average) if p.rating_average else 0
                    # ),
                    "created_at": p.created_at.isoformat(),
                }
                for p in products
            ],
            "total": total,
            "page": page,
            "limit": limit,
            "pages": (total + limit - 1) // limit,
        },
    }


@router.get("/stats", response_model=ProductStatsResponse)
async def get_product_stats(
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get product statistics"""
    # pylint: disable=not-callable
    total = (
        await db.execute(
            select(func.count(Products.id))
        )
    ).scalar()

    # active = (
    #     await db.execute(
    #         select(func.count(Products.id))
    #         .filter(Products.seller_id == current_user.id, Products.status == "active")
    #     )
    # ).scalar()

    # out_of_stock = (
    #     await db.execute(
    #         select(func.count(Products.id))
    #         .filter(
    #             Products.seller_id == current_user.id, Products.status == "out_of_stock"
    #         )
    #     )
    # ).scalar()

    # draft = (
    #     await db.execute(
    #         select(func.count(Products.id))
    #         .filter(Products.seller_id == current_user.id, Products.status == "draft")
    #     )
    # ).scalar()

    # low_stock = (
    #     await db.execute(
    #         select(func.count(Products.id))
    #         .filter(
    #             Products.seller_id == current_user.id,
    #             Products.quantity <= Products.low_stock_threshold,
    #             Products.status == "active",
    #         )
    #     )
    # ).scalar()

    # total_sales = (
    #     await db.execute(
    #         select(func.sum(Products.sales_count))
    #         .filter(Products.seller_id == current_user.id)
    #     )
    # ).scalar() or 0

    return {
        "status": "success",
        "message": "Product statistics retrieved",
        "data": {
            "total": total,
            # "active": active,
            # "out_of_stock": out_of_stock,
            # "draft": draft,
            # "low_stock": low_stock,
            # "total_sales": total_sales,
        },
    }


@router.get("/details/{product_id}")
async def get_product(
    product_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get single product details"""
    result = await db.execute(
        select(Products).filter(
            Products.id == product_id
        )
    )
    product = result.scalar_one_or_none()

    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Product not found"
        )

    return {
        "status": "success",
        "message": "Product retrieved successfully",
        "data": {
            "id": product.id,
            "seller_id": product.seller_id,
            "name": product.name,
            "slug": product.slug,
            "description": product.description,
            # "short_description": product.short_description,
            "price": float(product.price),
            # "compare_at_price": (
            # float(product.compare_at_price) if product.compare_at_price else None
            # ),
            # "cost_price": float(product.cost_price) if product.cost_price else None,
            # "sku": product.sku,
            # "barcode": product.barcode,
            "quantity": product.quantity,
            # "low_stock_threshold": product.low_stock_threshold,
            "category_id": product.category_id,
            # "brand": product.brand,
            # "tags": product.tags,
            "images": product.images.split(",") if product.images else [],
            # "video_url": product.video_url,
            # "has_variants": bool(product.has_variants),
            # "variants": product.variants,
            # "specifications": product.specifications,
            # "meta_title": product.meta_title,
            # "meta_description": product.meta_description,
            # "meta_keywords": product.meta_keywords,
            # "status": product.status,
            "is_featured": bool(product.is_featured),
            # "is_new": bool(product.is_new),
            # "is_on_sale": bool(product.is_on_sale),
            # "weight": float(product.weight) if product.weight else None,
            # "dimensions": product.dimensions,
            # "views_count": product.views_count or 0,
            # "sales_count": product.sales_count or 0,
            # "rating_average": (
            #     float(product.rating_average) if product.rating_average else 0
            # ),
            # "rating_count": product.rating_count or 0,
            "created_at": product.created_at.isoformat(),
            "updated_at": (
                product.updated_at.isoformat() if product.updated_at else None
            ),
            # "published_at": (
            #     product.published_at.isoformat() if product.published_at else None
            # ),
        },
    }


@router.post("/create", response_model=ProductCreateResponse)
async def create_product(
    name: str = Form(...),
    description: str = Form(...),
    price: Decimal = Form(...),
    quantity: int = Form(...),
    category_id: str = Form(...),
    short_description: Optional[str] = Form(None),
    compare_at_price: Optional[Decimal] = Form(None),
    brand: Optional[str] = Form(None),
    tags: Optional[str] = Form(None),
    sku: Optional[str] = Form(None),
    barcode: Optional[str] = Form(None),
    weight: Optional[Decimal] = Form(None),
    video_url: Optional[str] = Form(None),
    is_featured: bool = Form(False),
    # is_new: bool = Form(False),
    # is_on_sale: bool = Form(False),
    images: List[UploadFile] = File(...),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Create new product"""

    # Upload images
    image_paths = []
    for image in images[:10]:  # max 10 images
        path = await save_image(image, resize=(800, 800))
        path = str(path).strip()
        if isinstance(path, list):
            path = path[0]
        image_paths.append(f"/{path}")

    product = Products(
        id=str(uuid.uuid4()),
        seller_id=current_user.id,
        name=name,
        slug=name.lower().replace(" ", "-") + "-" + str(uuid.uuid4())[:8],
        description=description,
        short_description=short_description,
        price=price,
        compare_at_price=compare_at_price,
        quantity=quantity,
        category_id=category_id or "",
        brand=brand,
        tags=tags,
        sku=sku,
        barcode=barcode,
        weight=weight,
        video_url=video_url,
        # THE FIX
        images=json.dumps(image_paths, ensure_ascii=False),
        is_featured=1 if is_featured else 0,
        # is_new=1 if is_new else 0,
        # is_on_sale=1 if is_on_sale else 0,
        status="active",
    )

    db.add(product)
    await db.commit()
    await db.refresh(product)

    return {
        "status": "success",
        "message": "Product created successfully",
        "data": {
            "id": product.id,
            "name": product.name,
            "slug": product.slug,
            # "status": product.status,
        },
    }


# @router.post("/create", response_model=ProductCreateResponse)
# async def create_product(
#     name: str = Form(...),
#     description: str = Form(...),
#     price: float = Form(...),
#     quantity: int = Form(..., alias="quantity"),
#     category_id: str = Form(...),
#     short_description: Optional[str] = Form(None),
#     compare_at_price: Optional[float] = Form(None),
#     brand: Optional[str] = Form(None),
#     tags: Optional[str] = Form(None),
#     sku: Optional[str] = Form(None),
#     barcode: Optional[str] = Form(None),
#     weight: Optional[float] = Form(None),
#     video_url: Optional[str] = Form(None),
#     is_featured: bool = Form(False),
#     is_new: bool = Form(False),
#     is_on_sale: bool = Form(False),
#     # seller_id: str = Form(...),
#     images: List[UploadFile] = File(...),
#     current_user: Users = Depends(require_role("seller")),
#     db: Session = Depends(get_db),
# ):
#     """Create new product"""
#     # Upload images
#     image_paths = []
#     for image in images[:10]:  # max 10 images
#         path = await save_image(image, resize=(800, 800))
#         # Ensure it's a string
#         path = str(path).strip()
#         if isinstance(path, list):
#             path = path[0]
#         image_paths.append(f"/{path}")

#     # Create product
#     product = Products(
#         id=str(uuid.uuid4()),
#         seller_id=current_user.id,
#         name=name,
#         slug=name.lower().replace(" ", "-") + "-" + str(uuid.uuid4())[:8],
#         description=description,
#         short_description=short_description,
#         price=price,
#         compare_at_price=compare_at_price,
#         quantity=quantity,
#         category_id=category_id,
#         brand=brand,
#         tags=tags,
#         sku=sku,
#         barcode=barcode,
#         weight=weight,
#         video_url=video_url,
#         images=",".join(image_paths),
#         is_featured=1 if is_featured else 0,
#         is_new=1 if is_new else 0,
#         is_on_sale=1 if is_on_sale else 0,
#         status="draft",
#     )

#     db.add(product)
#     db.commit()
#     db.refresh(product)

#     return {
#         "status": "success",
#         "message": "Product created successfully",
#         "data": {
#             "id": product.id,
#             "name": product.name,
#             "slug": product.slug,
#             "status": product.status,
#         },
#     }


@router.put("/update/{product_id}")
async def update_product(
    product_id: str,
    name: Optional[str] = Form(None),
    description: Optional[str] = Form(None),
    price: Optional[Decimal] = Form(None),
    stock: Optional[int] = Form(None, alias="quantity"),
    category_id: Optional[str] = Form(None),
    short_description: Optional[str] = Form(None),
    compare_at_price: Optional[Decimal] = Form(None),
    brand: Optional[str] = Form(None),
    tags: Optional[str] = Form(None),
    sku: Optional[str] = Form(None),
    barcode: Optional[str] = Form(None),
    weight: Optional[Decimal] = Form(None),
    video_url: Optional[str] = Form(None),
    is_featured: Optional[bool] = Form(None),
    # is_new: Optional[bool] = Form(None),
    # is_on_sale: Optional[bool] = Form(None),
    images: List[UploadFile] = File(None),
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Update product"""
    result = await db.execute(
        select(Products).filter(
            Products.id == product_id
        )
    )
    product = result.scalar_one_or_none()

    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Product not found"
        )

    image_paths = []
    if images:
        for image in images[:10]:  # max 10 images
            path = await save_image(image, resize=(800, 800))
            path = str(path).strip()
            if isinstance(path, list):
                path = path[0]
            image_paths.append(f"/{path}")

    if image_paths:
        product.images = json.dumps(image_paths, ensure_ascii=False)
    # Update fields
    if name:
        product.name = name
        product.slug = name.lower().replace(" ", "-") + "-" + str(uuid.uuid4())[:8]
    if description:
        product.description = description
    if short_description is not None:
        product.short_description = short_description
    if price is not None:
        product.price = price
    if compare_at_price is not None:
        product.compare_at_price = compare_at_price
    if stock is not None:
        product.quantity = stock
    if category_id:
        product.category_id = category_id
    # if brand is not None:
    #     product.brand = brand
    # if tags is not None:
    #     product.tags = tags
    # if sku is not None:
    #     product.sku = sku
    # if barcode is not None:
    # product.barcode = barcode
    # if weight is not None:
    #     product.weight = weight
    # if video_url is not None:
    #     product.video_url = video_url
    # if is_featured is not None:
    #     product.is_featured = 1 if is_featured else 0
    # if is_new is not None:
    #     product.is_new = 1 if is_new else 0
    # if is_on_sale is not None:
    #     product.is_on_sale = 1 if is_on_sale else 0

    await db.commit()
    await db.refresh(product)

    return {
        "status": "success",
        "message": "Product updated successfully",
        "data": {"id": product.id, "name": product.name},
    }

@router.delete("/delete/{product_id}")
async def delete_product(
    product_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Delete product and clean up related wishlists"""
    
    # First, check if product exists
    result = await db.execute(
        select(Products).where(Products.id == product_id)
    )
    product = result.scalar_one_or_none()

    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, 
            detail="Product not found"
        )

    try:
        # Step 1: Remove references from wishlists (prevents NOT NULL violation)
        await db.execute(
            delete(Wishlist).where(Wishlist.product_id == product_id)
        )

        # Step 2: Delete the product
        await db.delete(product)

        # Step 3: Commit the transaction
        await db.commit()

        return {
            "status": "success", 
            "message": "Product deleted successfully"
        }

    except Exception as e:
        await db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to delete product: {str(e)}"
        )
# @router.delete("/delete/{product_id}")
# async def delete_product(
#     product_id: str,
#     current_user: Users = Depends(require_role("admin")),
#     db: AsyncSession = Depends(get_db),
# ):
#     """Delete product"""
#     result = await db.execute(
#         select(Products).filter(
#             Products.id == product_id
#         )
#     )
#     product = result.scalar_one_or_none()

#     if not product:
#         raise HTTPException(
#             status_code=status.HTTP_404_NOT_FOUND, detail="Product not found"
#         )
    
#     await db.execute(delete(Wishlist).where(Wishlist.product_id == product_id))

#     await db.delete(product)
#     await db.commit()

#     return {"status": "success", "message": "Product deleted successfully"}


@router.post("/activate/{product_id}", response_model=ProductStatusResponse)
async def activate_product(
    product_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Activate product"""
    result = await db.execute(
        select(Products).filter(
            Products.id == product_id
        )
    )
    product = result.scalar_one_or_none()

    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Product not found"
        )

    # product.status = "active"
    await db.commit()

    return {"status": "success", "message": "Product activated"}


@router.post("/deactivate/{product_id}", response_model=ProductStatusResponse)
async def deactivate_product(
    product_id: str,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Deactivate product"""
    result = await db.execute(
        select(Products).filter(
            Products.id == product_id
        )
    )
    product = result.scalar_one_or_none()

    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Product not found"
        )

    # product.status = "draft"
    await db.commit()

    return {"status": "success", "message": "Product deactivated"}


@router.post("/bulk-update-status", response_model=ProductStatusResponse)
async def bulk_update_status(
    request: BulkUpdateStatusRequest,
    current_user: Users = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Bulk update product status"""
    result = await db.execute(
        select(Products).filter(
            Products.id.in_(request.product_ids)
        )
    )
    products = result.scalars().all()

    if not products:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="No products found"
        )

    # for product in products:
    # product.status = request.status

    await db.commit()

    return {
        "status": "success",
        "message": f"{len(products)} products updated to {request.status}",
        "data": {"updated_count": len(products)},
    }
