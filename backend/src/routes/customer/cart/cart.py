# apps/plaza_customer/cart/cart.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.schemas_customer.cart.cart import (
    AddToCartRequest,
    UpdateCartItemRequest,
    CartSuccess,
    CartResponse,
    CartItemResponse
)
from sqlalchemy.orm import Session
from models.user import Users
from models.product import Products
from models.cart import Carts
from core.dependencies import get_current_active_user
from database import get_db
from typing import List
import json

router = APIRouter()


@router.get('/list', response_model=CartSuccess)
async def get_cart(
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get user's shopping cart"""
    # Get or create cart
    cart = db.query(Carts).filter(Carts.user_id == current_user.id).first()

    if not cart:
        cart = Carts(user_id=current_user.id, items=json.dumps([]))
        db.add(cart)
        db.commit()
        db.refresh(cart)

    # Parse cart items
    cart_items = json.loads(cart.items) if cart.items else []

    # Build response with product details
    items_response = []
    subtotal = 0

    for item in cart_items:
        product = db.query(Products).filter(
            Products.id == item['product_id']).first()
        if product:
            item_subtotal = float(product.price) * item['quantity']
            subtotal += item_subtotal

            items_response.append(CartItemResponse(
                product_id=product.id,
                product_name=product.name,
                product_image=product.images.split(
                    ',')[0] if product.images else None,
                # variant_id=item.get('variant_id'),
                # variant_name=None,  # TODO: Add variant support
                quantity=item['quantity'],
                price=product.price,
                subtotal=item_subtotal,
                in_stock=product.quantity > 0
            ))

    return CartSuccess(
        message="Cart retrieved successfully",
        data=CartResponse(
            id=cart.id,
            user_id=cart.user_id,
            items=items_response,
            total_items=len(items_response),
            subtotal=subtotal,
            created_at=cart.created_at,
            updated_at=cart.updated_at,
            tax=20,
            shipping=50,
            total=subtotal + 20 + 50
        )
    )


@router.post('/items/add', response_model=CartSuccess)
async def add_to_cart(
    data: AddToCartRequest,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Add item to cart"""
    # Verify product exists
    product = db.query(Products).filter(Products.id == data.product_id).first()
    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Product not found"
        )

    # Check stock
    if product.quantity < data.quantity:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Insufficient stock"
        )

    # Get or create cart
    cart = db.query(Carts).filter(Carts.user_id == current_user.id).first()
    if not cart:
        cart = Carts(user_id=current_user.id, items=json.dumps([]))
        db.add(cart)
        db.commit()
        db.refresh(cart)

    # Parse existing items
    cart_items = json.loads(cart.items) if cart.items else []

    # Check if item already exists
    item_exists = False
    for item in cart_items:
        if item['product_id'] == data.product_id : # and item.get('variant_id') == data.variant_id
            item['quantity'] += data.quantity
            item_exists = True
            break

    if not item_exists:
        cart_items.append({
            'product_id': data.product_id,
            # 'variant_id': data.variant_id,
            'quantity': data.quantity
        })

    # Update cart
    cart.items = json.dumps(cart_items)
    db.commit()
    db.refresh(cart)

    # Return updated cart
    return await get_cart(current_user, db)


@router.put('/items/update/{product_id}', response_model=CartSuccess)
async def update_cart_item(
    product_id: str,
    data: UpdateCartItemRequest,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Update cart item quantity"""
    cart = db.query(Carts).filter(Carts.user_id == current_user.id).first()
    if not cart:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Cart not found"
        )

    cart_items = json.loads(cart.items) if cart.items else []

    # Find and update item
    item_found = False
    for item in cart_items:
        if item['product_id'] == product_id:
            if data.quantity <= 0:
                cart_items.remove(item)
            else:
                item['quantity'] = data.quantity
            item_found = True
            break

    if not item_found:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Item not found in cart"
        )

    cart.items = json.dumps(cart_items)
    db.commit()
    db.refresh(cart)

    return await get_cart(current_user, db)


@router.delete('/items/delete/{product_id}', response_model=CartSuccess)
async def remove_from_cart(
    product_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Remove item from cart"""
    cart = db.query(Carts).filter(Carts.user_id == current_user.id).first()
    if not cart:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Cart not found"
        )

    cart_items = json.loads(cart.items) if cart.items else []
    cart_items = [
        item for item in cart_items if item['product_id'] != product_id]

    cart.items = json.dumps(cart_items)
    db.commit()
    db.refresh(cart)

    return await get_cart(current_user, db)


@router.delete('/clear', response_model=CartSuccess)
async def clear_cart(
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Clear entire cart"""
    cart = db.query(Carts).filter(Carts.user_id == current_user.id).first()
    if cart:
        cart.items = json.dumps([])
        db.commit()
        db.refresh(cart)

    return await get_cart(current_user, db)
