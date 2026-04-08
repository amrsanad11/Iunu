# schemas/schemas_customer/wallet/wallet.py
from pydantic import BaseModel
from typing import Optional, List, Literal
from datetime import datetime
import decimal


class AddFundsRequest(BaseModel):
    amount: decimal.Decimal
    payment_method: Literal["paymob", "stripe", "card"]
    payment_details: Optional[dict] = None


class WalletBalanceResponse(BaseModel):
    id: str
    user_id: str
    balance: decimal.Decimal
    created_at: datetime
    updated_at: Optional[datetime] = None


class WalletTransactionResponse(BaseModel):
    id: str
    wallet_id: str
    type: str  # credit, debit, refund, etc.
    amount: decimal.Decimal
    balance_after: decimal.Decimal
    description: Optional[str] = None
    reference_id: Optional[str] = None
    created_at: datetime


class TransactionListResponse(BaseModel):
    transactions: List[WalletTransactionResponse]
    total: int
    current_balance: decimal.Decimal


class WalletSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: WalletBalanceResponse


class TransactionListSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: TransactionListResponse


class WalletFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
