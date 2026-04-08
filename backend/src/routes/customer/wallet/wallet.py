# apps/plaza_customer/wallet/wallet.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.wallet.wallet import (
    AddFundsRequest,
    WalletBalanceResponse,
    WalletTransactionResponse,
    TransactionListResponse,
    WalletSuccess,
    TransactionListSuccess,
    WalletFailed
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from models.postgresql.users import Users
from models.postgresql.wallets import Wallets
from models.postgresql.wallettransactions import WalletTransactions
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db
import uuid
from datetime import datetime

router = APIRouter()


@router.get('/get', response_model=WalletSuccess)
async def get_wallet(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Get wallet balance"""
    result = await db.execute(select(Wallets).filter(Wallets.user_id == current_user.id))
    wallet = result.scalar_one_or_none()

    if not wallet:
        # Create wallet if doesn't exist
        wallet = Wallets(
            id=str(uuid.uuid4()),
            user_id=current_user.id,
            balance=0.0
        )
        db.add(wallet)
        await db.commit()
        await db.refresh(wallet)

    return WalletSuccess(
        message="Wallet retrieved successfully",
        data=WalletBalanceResponse(
            id=wallet.id,
            user_id=wallet.user_id,
            balance=wallet.balance, #type: ignore
            # currency="SAR",
            created_at=wallet.created_at, #type: ignore
            updated_at=wallet.updated_at
        )
    )


@router.post('/add-funds', response_model=WalletSuccess)
async def add_funds(
    data: AddFundsRequest,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Add funds to wallet"""
    if data.amount <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Amount must be greater than 0"
        )

    result = await db.execute(select(Wallets).filter(Wallets.user_id == current_user.id))
    wallet = result.scalar_one_or_none()

    if not wallet:
        wallet = Wallets(
            id=str(uuid.uuid4()),
            user_id=current_user.id,
            balance=0.0
        )
        db.add(wallet)
        await db.flush()

    # Create transaction
    transaction = WalletTransactions(
        id=str(uuid.uuid4()),
        wallet_id=wallet.id,
        type="credit",
        amount=data.amount,
        description=f"Added funds via {data.payment_method}",
        payment_method=data.payment_method,
        # reference_id=data.transaction_reference, 
        status="completed"
    )

    # Update balance
    wallet.balance += data.amount #type: ignore

    db.add(transaction)
    await db.commit()
    await db.refresh(wallet)

    return WalletSuccess(
        message="Funds added successfully",
        data=WalletBalanceResponse(
            id=wallet.id,
            user_id=wallet.user_id,
            balance=wallet.balance,
            # currency="SAR",
            created_at=wallet.created_at, #type: ignore
            updated_at=wallet.updated_at
        )
    )


@router.get('/transactions', response_model=TransactionListSuccess)
async def get_transactions(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Get wallet transactions"""
    result = await db.execute(select(Wallets).filter(Wallets.user_id == current_user.id))
    wallet = result.scalar_one_or_none()

    if not wallet:
        return TransactionListSuccess(
            message="No transactions found",
            data=TransactionListResponse(
                transactions=[],
                total=0,
                current_balance=0.0 #type: ignore
            )
        )

    result = await db.execute(
        select(WalletTransactions)
        .filter(WalletTransactions.wallet_id == wallet.id)
        .order_by(WalletTransactions.created_at.desc())
    )
    transactions = result.scalars().all()

    transactions_response = [
        WalletTransactionResponse(
            id=t.id,
            wallet_id=t.wallet_id,
            type=t.type,
            balance_after=wallet.balance, #type: ignore
            amount=t.amount,
            description=t.description,
            # payment_method=t.payment_method,
            reference_id=t.reference_id,
            # order_id=t.order_id,
            # status=t.status,
            created_at=t.created_at #type: ignore
        ) for t in transactions
    ]

    return TransactionListSuccess(
        message="Transactions retrieved successfully",
        data=TransactionListResponse(
            transactions=transactions_response,
            total=len(transactions_response),
            current_balance=wallet.balance #type: ignore
        )
    )
