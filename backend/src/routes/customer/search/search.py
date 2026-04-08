# apps/plaza_common/search/search.py

from fastapi import UploadFile, File, HTTPException
from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.products import Products
from databases_connection.postgres_db import get_db
from typing import Optional, List
import shutil
import os
import sys
from models.postgresql.products import Products
from models.postgresql.categories import Categories

# Append backend root to path to ensure imports work if needed
# sys.path.append(os.path.dirname(os.path.dirname(
#     os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))


router = APIRouter()
# Initialize Visual Search Model (Lazy loading or global)
# try:
#     vs_model = VisualSearch()
# except Exception as e:
#     print(f"Failed to initialize VisualSearch: {e}")
#     vs_model = None


@router.get('/products')
async def search_products(
    q: str = Query(..., min_length=1),
    category_id: Optional[str] = None,
    brand: Optional[str] = None,
    seller_id: Optional[str] = None,
    min_price: Optional[float] = None,
    max_price: Optional[float] = None,
    sort: Optional[str] = None,
    page: int = 1,
    limit: int = 10,

    db: AsyncSession = Depends(get_db)
):
    """Search products"""
    query = select(Products)

    # Text search
    if q:
        query = query.filter(
            (Products.name.contains(q)) |
            (Products.description.contains(q))
        )

    # Category filter
    if category_id:
        query = query.filter(Products.category_id == category_id)
    if brand:
        query = query.filter(Products.brand == brand)
    if seller_id:
        query = query.filter(Products.seller_id == seller_id)
    # Price range
    if min_price is not None:
        query = query.filter(Products.price >= min_price)
    if max_price is not None:
        query = query.filter(Products.price <= max_price)

    result = await db.execute(query.limit(limit).offset((page - 1) * limit))
    products = result.scalars().all()

    return {
        "status": "success",
        "data": {
            "products": [
                {
                    "id": p.id,
                    "name": p.name,
                    "slug": p.slug,
                    "price": p.price,
                    "description": p.description,
                    "compare_at_price": p.compare_at_price,
                    "category_id": p.category_id,
                    "brand": p.brand,
                    "quantity": p.quantity,
                    "status": p.status,

                    "images": p.images.split(',') if p.images else [],
                    # "rating_average": p.rating_average or 0,
                    # "rating_count": p.rating_count or 0,
                    "created_at": p.created_at,
                    "updated_at": p.updated_at,
                    "is_on_sale": p.compare_at_price and p.price < p.compare_at_price,
                    "in_stock": True if p.quantity and p.quantity > 0 else False,
                } for p in products
            ],
            "total": len(products),
            "query": q
        }
    }


@router.get('/suggestions')
async def search_suggestions(
    q: str = Query(..., min_length=1),
    page: int = 1,
    limit: int = 10,
    db: AsyncSession = Depends(get_db)
):
    """Get search suggestions"""
    result = await db.execute(
        select(Products)
        .filter(Products.name.contains(q))
        # .filter(Products.status == "active")
        .limit(limit)
        .offset((page - 1) * limit)
    )
    products = result.scalars().all()

    suggestions = [p.name for p in products]

    return {
        "status": "success",
        "data": {
            "suggestions": suggestions
        }
    }


@router.get('/trending')
async def trending_searches(
    page: int = 1,
    limit: int = 10,
    db: AsyncSession = Depends(get_db)
):
    """Get trending searches (simplified)"""
    # TODO: Implement actual trending logic based on search history
    trending = [
        "iPhone",
        "Samsung",
        "Laptop",
        "Headphones",
        "Watch"
    ]
    trending = trending[limit * (page - 1): limit * page]
    return {
        "status": "success",
        "data": {
            "trending": trending
        }
    }


VALID_IMAGE_EXTENSIONS = ('.jpg', '.jpeg', '.png', '.bmp')


# @router.post('/visual/index')
# async def index_products_visual_features(
#     limit: int = 100,
#     db: Session = Depends(get_db)
# ):
#     """
#     Index missing visual features for products.
#     """
#     if not vs_model:
#         raise HTTPException(
#             status_code=500, detail="Visual Search Model not initialized")

#     # Find products with images but no embedding
#     products = db.query(Products).filter(
#         Products.images.isnot(None),
#         Products.embedding_vector.is_(None)
#     ).limit(limit).all()

#     count = 0
#     errors = []

#     # 1️⃣ root المشروع
#     current_file = os.path.abspath(__file__)
#     project_root = os.path.dirname(os.path.dirname(
#         os.path.dirname(os.path.dirname(current_file))))
#     upload_dir = os.path.join(project_root, "upload")

#     for p in products:
#         images = p.images.split(',') if p.images else []
#         if not images:
#             continue

#         img_rel_path = images[0].strip().lstrip('/')
#         img_path = os.path.join(upload_dir, "images", img_rel_path)

#         if not os.path.exists(img_path):
#             errors.append(f"Image not found for product {p.id}: {img_path}")
#             continue

#         if not img_path.lower().endswith(VALID_IMAGE_EXTENSIONS):
#             errors.append(
#                 f"Skipping non-image file for product {p.id}: {img_path}")
#             continue

#         try:
#             features = vs_model.extract_features(img_path)
#             if features is not None:
#                 p.embedding_vector = vs_model.vector_to_string(features)
#                 count += 1
#         except Exception as e:
#             errors.append(
#                 f"Error extracting features for product {p.id}: {str(e)}")

#     db.commit()

#     return {
#         "status": "success",
#         "indexed_count": count,
#         "errors": errors
#     }


# @router.post('/visual/index')
# async def index_products_visual_features(
#     limit: int = 100,
#     db: Session = Depends(get_db)
# ):
#     """
#     Index missing visual features for products.
#     """
#     if not vs_model:
#         raise HTTPException(
#             status_code=500, detail="Visual Search Model not initialized")

#     # Find products with images but no embedding
#     products = db.query(Products).filter(
#         Products.images.isnot(None),
#         Products.embedding_vector.is_(None)
#     ).limit(limit).all()

#     count = 0
#     errors = []
#     import os

#     # 1️⃣ مسار الملف الحالي
#     current_file = os.path.abspath(__file__)

#     # 2️⃣ root المشروع (أعلى من backend)
#     project_root = os.path.dirname(os.path.dirname(
#         os.path.dirname(os.path.dirname(current_file))))

#     # 3️⃣ مسار upload
#     upload_dir = os.path.join(project_root, "upload")

#     # 4️⃣ مسار مجلد الصور في 2025/12
#     images_dir = os.path.join(upload_dir, "images", "2025", "12")

#     for p in products:
#         try:
#             images = p.images.split(',') if p.images else []
#             if not images:
#                 continue

#             # Try to find the image file
#             # Image paths in DB are usually relative to upload dir, e.g. "2023/10/file.jpg"
#             img_rel_path = images[0].strip()
#             # Remove leading slashes if any
#             img_rel_path = img_rel_path.lstrip('/')

#             img_path = os.path.join(images_dir, img_rel_path)

#             if not os.path.exists(img_path):
#                 # Try finding it in 'images' subdir if not found
#                 img_path_alt = os.path.join(images_dir, "images", img_rel_path)
#                 if os.path.exists(img_path_alt):
#                     img_path = img_path_alt
#                 else:
#                     # Log and skip
#                     errors.append(
#                         f"Image not found for product {p.id}: {img_path}")
#                     continue

#             # Extract features
#             features = vs_model.extract_features(img_path)
#             if features is not None:
#                 p.embedding_vector = vs_model.vector_to_string(features)
#                 count += 1
#         except Exception as e:
#             errors.append(f"Error indexing product {p.id}: {str(e)}")

#     db.commit()

#     return {
#         "status": "success",
#         "indexed_count": count,
#         "errors": errors
#     }


# @router.post('/visual')
# async def visual_search(
#     file: UploadFile = File(...),
#     limit: int = 10,
#     min_score: float = 0.5,
#     db: Session = Depends(get_db)
# ):
#     """
#     Search products by visual similarity to uploaded image.
#     """
#     if not vs_model:
#         raise HTTPException(
#             status_code=500, detail="Visual Search Model not initialized")

#     # Save uploaded file temporarily
#     temp_dir = "temp_visual_search"
#     os.makedirs(temp_dir, exist_ok=True)
#     temp_path = os.path.join(temp_dir, file.filename)

#     try:
#         with open(temp_path, "wb") as buffer:
#             shutil.copyfileobj(file.file, buffer)

#         # Extract features for query
#         query_features = vs_model.extract_features(temp_path)
#         if query_features is None:
#             raise HTTPException(
#                 status_code=400, detail="Could not extract features from image")

#         # Load all product embeddings
#         # NOTE: In production, use a vector DB (Pinecone, Milvus, pgvector).
#         # For now, we load from SQL.
#         indexed_products = db.query(Products).filter(
#             Products.embedding_vector.isnot(None)
#         ).all()

#         database_features = {}
#         product_map = {}

#         for p in indexed_products:
#             try:
#                 vec = vs_model.string_to_vector(p.embedding_vector)
#                 if vec is not None:
#                     database_features[p.id] = vec
#                     product_map[p.id] = p
#             except:
#                 continue

#         # Find similar
#         results = vs_model.find_similar_images(
#             query_features, database_features, top_k=limit)

#         # Format response
#         similar_products = []
#         for pid, score in results:
#             if score < min_score:
#                 continue
#             p = product_map.get(pid)
#             if p:
#                 similar_products.append({
#                     "id": p.id,
#                     "name": p.name,
#                     "slug": p.slug,
#                     "price": p.price,
#                     "images": p.images.split(',') if p.images else [],
#                     "similarity_score": score,
#                     "description": p.description,
#                     "brand": p.brand,
#                     "category_id": p.category_id,
#                     "quantity": p.quantity,
#                     "status": p.status,
#                     "seller_id": p.seller_id,
#                     "sku": p.sku,
#                     "barcode": p.barcode,
#                     "weight": p.weight,
#                     "dimensions": p.dimensions,
#                     "views_count": p.views_count,
#                     "sales_count": p.sales_count,
#                     "rating_average": p.rating_average,
#                     "rating_count": p.rating_count,
#                     "updated_at": p.updated_at,
#                     "published_at": p.published_at,
#                     "is_featured": p.is_featured,
#                     "is_new": p.is_new,
#                     "is_on_sale": p.is_on_sale,
#                     "low_stock_threshold": p.low_stock_threshold,
#                     "compare_at_price": p.compare_at_price,
#                     "cost_price": p.cost_price,
#                     "short_description": p.short_description,
#                     "meta_title": p.meta_title,
#                     "meta_description": p.meta_description,
#                     "meta_keywords": p.meta_keywords,
#                 })

#         return {
#             "status": "success",
#             "data": {
#                 "products": similar_products
#             }
#         }

#     finally:
#         # Cleanup
#         if os.path.exists(temp_path):
#             os.remove(temp_path)
