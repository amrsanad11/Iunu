# apps/plaza_common/category/categories.py
from sqlalchemy import select
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from models.postgresql.categories import Categories
from databases_connection.postgres_db import get_db
from schemas.customer.categorycopy.category import CategoryCreate, CategoryUpdate

router = APIRouter()


@router.get('/list')
async def list_categories(
    db: AsyncSession = Depends(get_db)
):
    """List all categories (public endpoint)"""
    categories = await db.execute(select(Categories).where(Categories.is_active == True))
    categories = categories.scalars().all()

    return {
        "status": "success",
        "data": {
            "categories": [
                {
                    "id": c.id,
                    "name": c.name,
                    "slug": c.slug,
                    "description": c.description,
                    "image_url": c.image_url,
                    "parent_id": c.parent_id,
                    "is_active": c.is_active,
                    "icon": c.icon
                } for c in categories
            ],
            "total": len(categories)
        }
    }


@router.get('/detail/{category_id}')
async def get_category(
    category_id: str,
    db: AsyncSession = Depends(get_db)
):
    """Get category details"""
    from fastapi import HTTPException

    category = await db.execute(select(Categories).where(Categories.id == category_id))
    category = category.scalars().first()

    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    return {
        "status": "success",
        "data": {
            "id": category.id,
            "name": category.name,
            "slug": category.slug,
            "description": category.description,
            "image_url": category.image_url,
            "parent_id": category.parent_id,
            "is_active": category.is_active
        }
    }


@router.get('/products/{category_id}')
async def get_category_products(
    category_id: str,
    db: AsyncSession = Depends(get_db)
):
    """Get products in category"""
    from models.postgresql.products import Products

    products = await db.execute(select(Products).where(
        Products.category_id == category_id,
        Products.status == "active"
    ))
    products = products.scalars().all()

    return {
        "status": "success",
        "data": {
            "products": [
                {
                    "id": p.id,
                    "name": p.name,
                    "slug": p.slug,
                    "price": p.price,
                    "images": p.images.split(',') if p.images else [],
                    # "rating_average": p.rating_average or 0
                } for p in products
            ],
            "total": len(products)
        }
    }


@router.get('/tree')
async def get_category_tree(
    db: AsyncSession = Depends(get_db)
):
    """Get category tree structure"""
    categories = await db.execute(select(Categories).where(Categories.is_active == True))
    categories = categories.scalars().all()

    # Build tree structure
    category_dict = {c.id: {
        "id": c.id,
        "name": c.name,
        "slug": c.slug,
        "parent_id": c.parent_id,
        "children": []
    } for c in categories}

    tree = []
    for cat_id, cat_data in category_dict.items():
        if cat_data["parent_id"]:
            parent = category_dict.get(cat_data["parent_id"])
            if parent:
                parent["children"].append(cat_data)
        else:
            tree.append(cat_data)

    return {
        "status": "success",
        "data": {
            "categories": tree
        }
    }


# update category 
@router.put('/update/{category_id}')
async def update_category(
    category_id: str,
    data: CategoryUpdate,
    db: AsyncSession = Depends(get_db)
):
    """Update category"""
    category = await db.execute(select(Categories).where(Categories.id == category_id))
    category = category.scalars().first()

    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    category.name = data.name #type: ignore
    category.slug = data.slug #type: ignore
    category.description = data.description
    category.image_url = data.image_url
    category.parent_id = data.parent_id
    category.is_active = data.is_active #type: ignore
    category.icon = data.icon
    category.sort_order = data.sort_order
    db.add(category)
    await db.commit()
    await db.refresh(category)

    return {
        "status": "success",
        "data": {
            "id": category.id,
            "name": category.name,
            "slug": category.slug,
            "description": category.description,
            "image_url": category.image_url,
            "parent_id": category.parent_id,
            "is_active": category.is_active,
            "icon": category.icon,
            "sort_order": category.sort_order
        }
    }

# create category  
@router.post('/create')
async def create_category(
    data: CategoryCreate,
    db: AsyncSession = Depends(get_db)
):
    """Create category"""
    category = Categories(
        name=data.name,
        slug=data.slug,
        description=data.description,
        image_url=data.image_url,
        parent_id=data.parent_id,
        is_active=data.is_active,
        icon=data.icon,
        sort_order=data.sort_order
    )
    db.add(category)
    await db.commit()
    await db.refresh(category)

    return {
        "status": "success",
        "data": {
            "id": category.id,
            "name": category.name,
            "slug": category.slug,
            "description": category.description,
            "image_url": category.image_url,
            "parent_id": category.parent_id,
            "is_active": category.is_active,
            "icon": category.icon,
            "sort_order": category.sort_order
        }
    }

# delete category
@router.delete('/delete/{category_id}')
async def delete_category(
    category_id: str,
    db: AsyncSession = Depends(get_db)
):
    """Delete category"""
    category = await db.execute(select(Categories).where(Categories.id == category_id))
    category = category.scalars().first()

    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    await db.delete(category)
    await db.commit()

    return {"status": "success", "message": "Category deleted"}