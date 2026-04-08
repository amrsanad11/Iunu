# apps/plaza_customer/cart/cart.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.cart.cart import (
    AddToCartRequest,
    UpdateCartItemRequest,
    CartSuccess,
    CartResponse,
    CartItemResponse,
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from models.postgresql.products import Products
from models.postgresql.carts import Carts
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db
from typing import List
import json

router = APIRouter()


@router.get("/list", response_model=CartSuccess)
async def get_cart(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Get user's shopping cart"""
    # Get or create cart
    result = await db.execute(select(Carts).filter(Carts.user_id == current_user.id))
    cart = result.scalar_one_or_none()

    if not cart:
        cart = Carts(user_id=current_user.id, items=json.dumps([]))
        db.add(cart)
        await db.commit()
        await db.refresh(cart)

    # Parse cart items
    cart_items = json.loads(cart.items) if cart.items else []

    # Build response with product details
    items_response = []
    subtotal = 0

    for item in cart_items:
        result = await db.execute(
            select(Products).filter(Products.id == item["product_id"])
        )
        product = result.scalar_one_or_none()
        if product:
            item_subtotal = float(product.price) * item["quantity"]
            subtotal += item_subtotal

            items_response.append(
                CartItemResponse(
                    product_id=product.id, #type: ignore
                    product_name=product.name,
                    product_image=(
                        product.images.split(",")[0] if product.images else None
                    ),
                    # variant_id=item.get('variant_id'),
                    # variant_name=None,  # TODO: Add variant support
                    quantity=item["quantity"],
                    price=product.price,
                    subtotal=item_subtotal,
                    in_stock=product.quantity > 0 if product.quantity else False,
                )
            )

    return CartSuccess(
        message="Cart retrieved successfully",
        data=CartResponse(
            id=cart.id,  # type: ignore
            user_id=cart.user_id, # type: ignore
            items=items_response,
            total_items=len(items_response),
            subtotal=subtotal,  # type: ignore
            created_at=cart.created_at,
            updated_at=cart.updated_at,
            tax=20,  # type: ignore
            shipping=50,  # type: ignore
            total=subtotal + 20 + 50,  # type: ignore
        ),
    )


@router.post("/items/add", response_model=CartSuccess)
async def add_to_cart(
    data: AddToCartRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Add item to cart"""
    # Verify product exists
    result = await db.execute(select(Products).filter(Products.id == data.product_id))
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Product not found"
        )

    # Check stock
    if product.quantity < data.quantity:  # type: ignore
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Insufficient stock"
        )

    # Get or create cart
    result = await db.execute(select(Carts).filter(Carts.user_id == current_user.id))
    cart = result.scalar_one_or_none()
    if not cart:
        cart = Carts(user_id=current_user.id, items=json.dumps([]))
        db.add(cart)
        await db.commit()
        await db.refresh(cart)

    # Parse existing items
    cart_items = json.loads(cart.items) if cart.items else []

    # Check if item already exists
    item_exists = False
    for item in cart_items:
        if (
            item["product_id"] == str(data.product_id)
        ):  # and item.get('variant_id') == data.variant_id
            item["quantity"] += data.quantity
            item_exists = True
            break

    if not item_exists:
        cart_items.append(
            {
                "product_id": str(data.product_id),
                # 'variant_id': data.variant_id,
                "quantity": data.quantity,
            }
        )

    # Update cart
    cart.items = json.dumps(cart_items)
    await db.commit()
    await db.refresh(cart)

    # Return updated cart
    return await get_cart(current_user, db)


@router.put("/items/update/{product_id}", response_model=CartSuccess)
async def update_cart_item(
    product_id: str,
    data: UpdateCartItemRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Update cart item quantity"""
    result = await db.execute(select(Carts).filter(Carts.user_id == current_user.id))
    cart = result.scalar_one_or_none()
    if not cart:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Cart not found"
        )

    cart_items = json.loads(cart.items) if cart.items else []

    # Find and update item
    item_found = False
    for item in cart_items:
        if item["product_id"] == product_id:
            if data.quantity <= 0:
                cart_items.remove(item)
            else:
                item["quantity"] = data.quantity
            item_found = True
            break

    if not item_found:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Item not found in cart"
        )

    cart.items = json.dumps(cart_items)
    await db.commit()
    await db.refresh(cart)

    return await get_cart(current_user, db)


@router.delete("/items/delete/{product_id}", response_model=CartSuccess)
async def remove_from_cart(
    product_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Remove item from cart"""
    result = await db.execute(select(Carts).filter(Carts.user_id == current_user.id))
    cart = result.scalar_one_or_none()
    if not cart:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Cart not found"
        )

    cart_items = json.loads(cart.items) if cart.items else []
    cart_items = [item for item in cart_items if item["product_id"] != product_id]

    cart.items = json.dumps(cart_items)
    await db.commit()
    await db.refresh(cart)

    return await get_cart(current_user, db)


@router.delete("/clear", response_model=CartSuccess)
async def clear_cart(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Clear entire cart"""
    result = await db.execute(select(Carts).filter(Carts.user_id == current_user.id))
    cart = result.scalar_one_or_none()
    if cart:
        cart.items = json.dumps([])
        await db.commit()
        await db.refresh(cart)

    return await get_cart(current_user, db)
