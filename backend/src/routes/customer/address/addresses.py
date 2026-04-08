# apps/plaza_customer/address/addresses.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.address.address import (
    CreateAddressRequest,
    UpdateAddressRequest,
    AddressSuccess,
    AddressListSuccess,
    AddressResponse,
    AddressListResponse,
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, update
from models.postgresql.users import Users
from models.postgresql.addresses import Addresses
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db
import uuid

router = APIRouter()


# List user's addresses
@router.get("/list", response_model=AddressListSuccess)
async def list_addresses(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """List user's addresses"""
    result = await db.execute(select(Addresses).filter(Addresses.user_id == current_user.id))
    addresses = result.scalars().all()

    return AddressListSuccess(
        message="Addresses retrieved successfully",
        data=AddressListResponse(
            addresses=[AddressResponse(**addr.__dict__) for addr in addresses],
            total=len(addresses),
        ),
    )


# Create new address
@router.post("/create", response_model=AddressSuccess)
async def create_address(
    data: CreateAddressRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Create new address"""
    # If this is default, unset other defaults
    if data.is_default:
        await db.execute(
            update(Addresses)
            .where(Addresses.user_id == current_user.id, Addresses.is_default == True)
            .values(is_default=False)
        )

    address = Addresses(id=str(uuid.uuid4()), user_id=current_user.id, **data.dict())

    db.add(address)
    await db.commit()
    await db.refresh(address)

    return AddressSuccess(
        message="Address created successfully", data=AddressResponse(**address.__dict__)
    )


# Update address
@router.put("/update/{address_id}", response_model=AddressSuccess)
async def update_address(
    address_id: str,
    data: UpdateAddressRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Update address"""
    result = await db.execute(
        select(Addresses)
        .filter(Addresses.id == address_id, Addresses.user_id == current_user.id)
    )
    address = result.scalar_one_or_none()

    if not address:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Address not found"
        )

    # If setting as default, unset others
    if data.is_default:
        await db.execute(
            update(Addresses)
            .where(Addresses.user_id == current_user.id, Addresses.id != address_id)
            .values(is_default=False)
        )

    # Update fields
    for key, value in data.dict(exclude_unset=True).items():
        setattr(address, key, value)

    await db.commit()
    await db.refresh(address)

    return AddressSuccess(
        message="Address updated successfully", data=AddressResponse(**address.__dict__)
    )


@router.delete("/delete/{address_id}")
async def delete_address(
    address_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Delete address"""
    result = await db.execute(
        select(Addresses)
        .filter(Addresses.id == address_id, Addresses.user_id == current_user.id)
    )
    address = result.scalar_one_or_none()

    if not address:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Address not found"
        )

    await db.delete(address)
    await db.commit()

    return {"status": "success", "message": "Address deleted successfully"}


@router.post("/set-default/{address_id}", response_model=AddressSuccess)
async def set_default_address(
    address_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db),
):
    """Set address as default"""
    result = await db.execute(
        select(Addresses)
        .filter(Addresses.id == address_id, Addresses.user_id == current_user.id)
    )
    address = result.scalar_one_or_none()

    if not address:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Address not found"
        )

    # Unset all other defaults
    await db.execute(
        update(Addresses)
        .where(Addresses.user_id == current_user.id)
        .values(is_default=False)
    )

    address.is_default = True
    await db.commit()
    await db.refresh(address)

    return AddressSuccess(
        message="Default address updated successfully",
        data=AddressResponse(**address.__dict__),
    )
