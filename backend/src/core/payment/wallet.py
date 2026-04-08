# core/payment/wallet.py
from typing import Dict, Any, Optional
from decimal import Decimal
from .base import PaymentGateway, PaymentStatus
from sqlalchemy.orm import Session
from models.postgresql.wallets import Wallets
from models.postgresql.wallettransactions import WalletTransactions
import uuid
from datetime import datetime


class WalletGateway(PaymentGateway):
    """Internal wallet payment gateway"""

    def __init__(self, config: Dict[str, Any], db: Session):
        super().__init__(config)
        self.db = db

    async def create_payment(
        self,
        order_id: str,
        amount: Decimal,
        currency: str,
        customer_info: Dict[str, Any],
        metadata: Optional[Dict[str, Any]] = None
    ) -> Dict[str, Any]:
        """Process wallet payment"""

        user_id = customer_info.get("user_id")

        # Get wallet
        wallet = self.db.query(Wallets).filter(
            Wallets.user_id == user_id
        ).first()

        if not wallet:
            return {
                "payment_id": None,
                "payment_url": None,
                "status": PaymentStatus.FAILED,
                "gateway": "wallet",
                "error": "Wallet not found"
            }

        # Check balance
        if wallet.balance < amount:
            return {
                "payment_id": None,
                "payment_url": None,
                "status": PaymentStatus.FAILED,
                "gateway": "wallet",
                "error": "Insufficient balance"
            }

        # Deduct amount
        wallet.balance -= amount
        wallet.updated_at = datetime.utcnow()

        # Create transaction
        transaction = WalletTransactions(
            id=str(uuid.uuid4()),
            wallet_id=wallet.id,
            type="debit",
            amount=amount,
            description=f"Payment for order #{order_id}",
            reference_id=order_id,
            status="completed",
            created_at=datetime.utcnow()
        )

        self.db.add(transaction)
        self.db.commit()
        self.db.refresh(transaction)

        return {
            "payment_id": transaction.id,
            "payment_url": None,  # No redirect needed
            "status": PaymentStatus.SUCCESS,
            "gateway": "wallet",
            "transaction_id": transaction.id
        }

    async def verify_payment(
        self,
        payment_id: str,
        transaction_id: Optional[str] = None
    ) -> Dict[str, Any]:
        """Verify wallet payment"""

        transaction = self.db.query(WalletTransactions).filter(
            WalletTransactions.id == payment_id
        ).first()

        if not transaction:
            return {
                "status": PaymentStatus.FAILED,
                "amount": Decimal(0),
                "transaction_id": payment_id,
                "gateway_response": {}
            }

        return {
            "status": PaymentStatus.SUCCESS if transaction.status == "completed" else PaymentStatus.FAILED,
            "amount": transaction.amount,
            "transaction_id": transaction.id,
            "gateway_response": {
                "wallet_id": transaction.wallet_id,
                "type": transaction.type
            }
        }

    async def refund_payment(
        self,
        payment_id: str,
        amount: Optional[Decimal] = None
    ) -> Dict[str, Any]:
        """Refund wallet payment"""

        # Get original transaction
        original_tx = self.db.query(WalletTransactions).filter(
            WalletTransactions.id == payment_id
        ).first()

        if not original_tx:
            raise ValueError("Transaction not found")

        refund_amount = amount or original_tx.amount

        # Get wallet
        wallet = self.db.query(Wallets).filter(
            Wallets.id == original_tx.wallet_id
        ).first()

        # Add refund amount back
        wallet.balance += refund_amount
        wallet.updated_at = datetime.utcnow()

        # Create refund transaction
        refund_tx = WalletTransactions(
            id=str(uuid.uuid4()),
            wallet_id=wallet.id,
            type="credit",
            amount=refund_amount,
            description=f"Refund for transaction {payment_id}",
            reference_id=original_tx.reference_id,
            status="completed",
            created_at=datetime.utcnow()
        )

        self.db.add(refund_tx)
        self.db.commit()
        self.db.refresh(refund_tx)

        return {
            "refund_id": refund_tx.id,
            "status": PaymentStatus.REFUNDED,
            "amount": refund_amount
        }

    async def handle_webhook(
        self,
        payload: Dict[str, Any],
        headers: Dict[str, str]
    ) -> Dict[str, Any]:
        """Wallet doesn't use webhooks"""
        return {"status": "not_applicable"}
