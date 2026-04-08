# apps/plaza_customer/wallet/wallet.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.schemas_customer.wallet.wallet import (
    AddFundsRequest,
    WalletBalanceResponse,
    WalletTransactionResponse,
    TransactionListResponse,
    WalletSuccess,
    TransactionListSuccess,
    WalletFailed
)
from sqlalchemy.orm import Session
from models.user import Users
from models.wallet import Wallets
from models.wallettransactions import WalletTransactions
from core.dependencies import get_current_active_user
from database import get_db
import uuid
from datetime import datetime

router = APIRouter()


@router.get('/get', response_model=WalletSuccess)
async def get_wallet(
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get wallet balance"""
    wallet = db.query(Wallets).filter(
        Wallets.user_id == current_user.id).first()

    if not wallet:
        # Create wallet if doesn't exist
        wallet = Wallets(
            id=str(uuid.uuid4()),
            user_id=current_user.id,
            balance=0.0
        )
        db.add(wallet)
        db.commit()
        db.refresh(wallet)

    return WalletSuccess(
        message="Wallet retrieved successfully",
        data=WalletBalanceResponse(
            id=wallet.id,
            user_id=wallet.user_id,
            balance=wallet.balance,
            currency="SAR",
            created_at=wallet.created_at,
            updated_at=wallet.updated_at
        )
    )


@router.post('/add-funds', response_model=WalletSuccess)
async def add_funds(
    data: AddFundsRequest,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Add funds to wallet"""
    if data.amount <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Amount must be greater than 0"
        )

    wallet = db.query(Wallets).filter(
        Wallets.user_id == current_user.id).first()

    if not wallet:
        wallet = Wallets(
            id=str(uuid.uuid4()),
            user_id=current_user.id,
            balance=0.0
        )
        db.add(wallet)
        db.flush()

    # Create transaction
    transaction = WalletTransactions(
        id=str(uuid.uuid4()),
        wallet_id=wallet.id,
        type="credit",
        amount=data.amount,
        description=f"Added funds via {data.payment_method}",
        payment_method=data.payment_method,
        reference_id=data.transaction_reference,
        status="completed"
    )

    # Update balance
    wallet.balance += data.amount

    db.add(transaction)
    db.commit()
    db.refresh(wallet)

    return WalletSuccess(
        message="Funds added successfully",
        data=WalletBalanceResponse(
            id=wallet.id,
            user_id=wallet.user_id,
            balance=wallet.balance,
            currency="SAR",
            created_at=wallet.created_at,
            updated_at=wallet.updated_at
        )
    )


@router.get('/transactions', response_model=TransactionListSuccess)
async def get_transactions(
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get wallet transactions"""
    wallet = db.query(Wallets).filter(
        Wallets.user_id == current_user.id).first()

    if not wallet:
        return TransactionListSuccess(
            message="No transactions found",
            data={
                "transactions": [],
                "total": 0
            }
        )

    transactions = db.query(WalletTransactions).filter(
        WalletTransactions.wallet_id == wallet.id
    ).order_by(WalletTransactions.created_at.desc()).all()

    transactions_response = [
        WalletTransactionResponse(
            id=t.id,
            wallet_id=t.wallet_id,
            type=t.type,
            amount=t.amount,
            description=t.description,
            payment_method=t.payment_method,
            reference_id=t.reference_id,
            order_id=t.order_id,
            status=t.status,
            created_at=t.created_at
        ) for t in transactions
    ]

    return TransactionListSuccess(
        message="Transactions retrieved successfully",
        data={
            "transactions": transactions_response,
            "total": len(transactions_response)
        }
    )
