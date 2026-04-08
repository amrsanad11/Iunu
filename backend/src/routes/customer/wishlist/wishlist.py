# apps/plaza_customer/wishlist/wishlist.py
from fastapi import APIRouter, Depends, status, HTTPException

# apps/plaza_customer/wishlist/wishlist.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.wishlist.wishlist import (
    AddToWishlistRequest,
    WishlistSuccess,
    WishlistResponse,
    WishlistItemResponse,
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func
from models.postgresql.users import Users
from models.postgresql.products import Products
from models.postgresql.wishlists import Wishlists
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db
import uuid

router = APIRouter()


async def fetch_wishlist(current_user: Users, db: AsyncSession) -> WishlistResponse:
    """Return WishlistResponse, used internally by endpoints"""
    result = await db.execute(
        select(Wishlists).filter(Wishlists.user_id == current_user.id)
    )
    wishlist_items = result.scalars().all()

    items_response = []
    for wishlist_item in wishlist_items:
        result_product = await db.execute(
            select(Products).filter(Products.id == wishlist_item.product_id)
        )
        product = result_product.scalar_one_or_none()
        if product:
            items_response.append(
                WishlistItemResponse(
                    id=wishlist_item.id, #type: ignore
                    product_id=product.id, #type: ignore
                    product_name=product.name,
                    product_slug=product.slug,
                    product_image=(
                        product.images.split(",")[0] if product.images else None
                    ),
                    price=product.price,
                    compare_at_price=product.compare_at_price,
                    # is_on_sale=product.compare_at_price and product.price < product.compare_at_price,
                    in_stock=product.quantity is not None and product.quantity > 0,
                    # rating_average=product.rating_average or 0,
                    # rating_count=product.rating_count or 0,
                    # created_at=wishlist_item.created_at,
                )
            )

    return WishlistResponse(items=items_response, total=len(items_response))


# @router.get("/list", response_model=WishlistSuccess)
# async def get_wishlist(
#     current_user: Users = Depends(get_current_active_user),
#     db: Session = Depends(get_db),
# ):
#     """Get user's wishlist"""
#     wishlist_items = (
#         db.query(Wishlists).filter(Wishlists.user_id == current_user.id).all()
#     )

#     items_response = []
#     for wishlist_item in wishlist_items:
#         product = (
#             db.query(Products).filter(Products.id ==
#                                       wishlist_item.product_id).first()
#         )
#         if product:
#             items_response.append(
#                 WishlistItemResponse(
#                     id=wishlist_item.id,
#                     product_id=product.id,
#                     product_name=product.name,
#                     product_slug=product.slug,
#                     product_image=(
#                         product.images.split(
#                             ",")[0] if product.images else None
#                     ),
#                     price=product.price,
#                     compare_at_price=product.compare_at_price,
#                     is_on_sale=product.compare_at_price
#                     and product.price < product.compare_at_price,
#                     in_stock=product.quantity > 0,
#                     rating_average=product.rating_average or 0,
#                     rating_count=product.rating_count or 0,
#                     created_at=wishlist_item.created_at,
#                 )
#             )

#     return WishlistSuccess(
#         message="Wishlist retrieved successfully",
#         data=WishlistResponse(items=items_response, total=len(items_response)),
#     )


@router.get("/list", response_model=WishlistSuccess)
async def get_wishlist(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    wishlist = await fetch_wishlist(current_user, db)
    return WishlistSuccess(
        message="Wishlist retrieved successfully",
        data=wishlist,
    )


# @router.post("/add", response_model=WishlistSuccess)
# async def add_to_wishlist(
#     data: AddToWishlistRequest,
#     current_user: Users = Depends(get_current_active_user),
#     db: Session = Depends(get_db),
# ):
#     """Add product to wishlist"""
#     # Check if product exists
#     product = db.query(Products).filter(Products.id == data.product_id).first()
#     if not product:
#         raise HTTPException(
#             status_code=status.HTTP_404_NOT_FOUND, detail="Product not found"
#         )

#     # Check if already in wishlist
#     existing = (
#         db.query(Wishlists)
#         .filter(
#             Wishlists.user_id == current_user.id,
#             Wishlists.product_id == data.product_id,
#         )
#         .first()
#     )

#     if existing:
#         raise HTTPException(
#             status_code=status.HTTP_400_BAD_REQUEST,
#             detail="Product already in wishlist",
#         )

#     wishlist_item = Wishlists(
#         id=str(uuid.uuid4()), user_id=current_user.id, product_id=data.product_id
#     )

#     db.add(wishlist_item)
#     db.commit()

#     return await get_wishlist(current_user, db)


@router.post("/add", response_model=WishlistSuccess)
async def add_to_wishlist(
    data: AddToWishlistRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(select(Products).filter(Products.id == data.product_id))
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    result_existing = await db.execute(
        select(Wishlists).filter(
            Wishlists.user_id == current_user.id,
            Wishlists.product_id == data.product_id,
        )
    )
    existing = result_existing.scalar_one_or_none()

    if existing:
        raise HTTPException(status_code=400, detail="Product already in wishlist")

    wishlist_item = Wishlists(
        id=str(uuid.uuid4()), user_id=current_user.id, product_id=data.product_id
    )
    db.add(wishlist_item)
    await db.commit()

    wishlist = await fetch_wishlist(current_user, db)
    return WishlistSuccess(message="Product added to wishlist", data=wishlist)


@router.delete("/delete/{product_id}", response_model=WishlistSuccess)
async def remove_from_wishlist(
    product_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Remove product from wishlist"""
    result = await db.execute(
        select(Wishlists).filter(
            Wishlists.user_id == current_user.id, Wishlists.product_id == product_id
        )
    )
    wishlist_item = result.scalar_one_or_none()

    if not wishlist_item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Product not in wishlist"
        )

    await db.delete(wishlist_item)
    await db.commit()

    return await get_wishlist(current_user, db)


@router.get("/count", response_model=WishlistResponse)
async def get_wishlist_count(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Get wishlist"""
    # This seemingly unused query was present in original code:
    # wishlist_items = (
    #     await db.execute(select(Wishlists).filter(Wishlists.user_id == current_user.id))
    # ).scalars().all()

    """Get wishlist count"""
    # Count query
    result = await db.execute(
        select(func.count())
        .select_from(Wishlists)
        .filter(Wishlists.user_id == current_user.id)
    )
    count = result.scalar() or 0

    return WishlistResponse(
        items=[],
        total=count,
    )


# @router.get("/toggle/{product_id}", response_model=WishlistSuccess)
# async def toggle_wishlist(
#     product_id: str,
#     current_user: Users = Depends(get_current_active_user),
#     db: Session = Depends(get_db),
# ):
#     """Toggle product in wishlist"""
#     existing = (
#         db.query(Wishlists)
#         .filter(
#             Wishlists.user_id == current_user.id, Wishlists.product_id == product_id
#         )
#         .first()
#     )

#     if existing:
#         db.delete(existing)
#         db.commit()
#         return WishlistSuccess(
#             message="Product removed from wishlist",
#             data=await get_wishlist(current_user, db),
#         )
#     else:
#         wishlist_item = Wishlists(
#             id=str(uuid.uuid4()), user_id=current_user.id, product_id=product_id
#         )

#         db.add(wishlist_item)
#         db.commit()

#         return WishlistSuccess(
#             message="Product added to wishlist",
#             data=await get_wishlist(current_user, db),
#         )


@router.get("/toggle/{product_id}", response_model=WishlistSuccess)
async def toggle_wishlist(
    product_id: uuid.UUID,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(
        select(Wishlists).filter(
            Wishlists.user_id == current_user.id, Wishlists.product_id == product_id
        )
    )
    existing = result.scalar_one_or_none()

    if existing:
        await db.delete(existing)
        await db.commit()
        wishlist = await fetch_wishlist(current_user, db)
        return WishlistSuccess(message="Product removed from wishlist", data=wishlist)
    else:
        wishlist_item = Wishlists(
            id=str(uuid.uuid4()), user_id=current_user.id, product_id=product_id
        )
        db.add(wishlist_item)
        await db.commit()
        wishlist = await fetch_wishlist(current_user, db)
        return WishlistSuccess(message="Product added to wishlist", data=wishlist)
