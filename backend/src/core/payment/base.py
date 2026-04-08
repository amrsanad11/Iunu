# core/payment/base.py
from abc import ABC, abstractmethod
from typing import Dict, Any, Optional
from decimal import Decimal


class PaymentGateway(ABC):
    """Base class for all payment gateways"""

    def __init__(self, config: Dict[str, Any]):
        self.config = config

    @abstractmethod
    async def create_payment(
        self,
        order_id: str,
        amount: Decimal,
        currency: str,
        customer_info: Dict[str, Any],
        metadata: Optional[Dict[str, Any]] = None
    ) -> Dict[str, Any]:
        """
        Create a payment transaction

        Returns:
            {
                "payment_id": str,
                "payment_url": str (for redirect),
                "status": str,
                "gateway": str
            }
        """
        pass

    @abstractmethod
    async def verify_payment(
        self,
        payment_id: str,
        transaction_id: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Verify payment status

        Returns:
            {
                "status": str (success, failed, pending),
                "amount": Decimal,
                "transaction_id": str,
                "gateway_response": Dict
            }
        """
        pass

    @abstractmethod
    async def refund_payment(
        self,
        payment_id: str,
        amount: Optional[Decimal] = None
    ) -> Dict[str, Any]:
        """
        Refund a payment (full or partial)

        Returns:
            {
                "refund_id": str,
                "status": str,
                "amount": Decimal
            }
        """
        pass

    @abstractmethod
    async def handle_webhook(
        self,
        payload: Dict[str, Any],
        headers: Dict[str, str]
    ) -> Dict[str, Any]:
        """
        Handle webhook notifications from payment gateway

        Returns:
            {
                "order_id": str,
                "status": str,
                "transaction_id": str
            }
        """
        pass


class PaymentStatus:
    """Payment status constants"""
    PENDING = "pending"
    SUCCESS = "success"
    FAILED = "failed"
    REFUNDED = "refunded"
    CANCELLED = "cancelled"
