# core/payment/tamara.py
import httpx
from typing import Dict, Any, Optional
from decimal import Decimal
from .base import PaymentGateway, PaymentStatus


class TamaraGateway(PaymentGateway):
    """Tamara Buy Now Pay Later for Saudi Arabia"""

    BASE_URL = "https://api.tamara.co"

    async def create_payment(
        self,
        order_id: str,
        amount: Decimal,
        currency: str,
        customer_info: Dict[str, Any],
        metadata: Optional[Dict[str, Any]] = None
    ) -> Dict[str, Any]:
        """Create Tamara checkout session"""

        headers = {
            "Authorization": f"Bearer {self.config['api_token']}",
            "Content-Type": "application/json"
        }

        payload = {
            "order_reference_id": order_id,
            "total_amount": {
                "amount": str(amount),
                "currency": currency
            },
            "description": f"Order #{order_id}",
            "country_code": "SA",
            "payment_type": "PAY_BY_INSTALMENTS",
            "instalments": 3,
            "locale": "en_US",
            "items": metadata.get("items", []) if metadata else [],
            "consumer": {
                "first_name": customer_info.get("first_name"),
                "last_name": customer_info.get("last_name"),
                "phone_number": customer_info.get("phone"),
                "email": customer_info.get("email")
            },
            "shipping_address": metadata.get("shipping_address", {}) if metadata else {},
            "merchant_url": {
                "success": self.config["success_url"],
                "failure": self.config["failure_url"],
                "cancel": self.config["cancel_url"],
                "notification": self.config["webhook_url"]
            }
        }

        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{self.BASE_URL}/checkout",
                json=payload,
                headers=headers
            )
            data = response.json()

            return {
                "payment_id": data["order_id"],
                "payment_url": data["checkout_url"],
                "status": PaymentStatus.PENDING,
                "gateway": "tamara"
            }

    async def verify_payment(
        self,
        payment_id: str,
        transaction_id: Optional[str] = None
    ) -> Dict[str, Any]:
        """Verify Tamara payment"""

        headers = {
            "Authorization": f"Bearer {self.config['api_token']}"
        }

        async with httpx.AsyncClient() as client:
            response = await client.get(
                f"{self.BASE_URL}/orders/{payment_id}",
                headers=headers
            )
            data = response.json()

            status_map = {
                "approved": PaymentStatus.SUCCESS,
                "authorised": PaymentStatus.SUCCESS,
                "declined": PaymentStatus.FAILED,
                "expired": PaymentStatus.FAILED,
                "new": PaymentStatus.PENDING
            }

            return {
                "status": status_map.get(data["status"], PaymentStatus.PENDING),
                "amount": Decimal(data["total_amount"]["amount"]),
                "transaction_id": payment_id,
                "gateway_response": data
            }

    async def refund_payment(
        self,
        payment_id: str,
        amount: Optional[Decimal] = None
    ) -> Dict[str, Any]:
        """Refund Tamara payment"""

        headers = {
            "Authorization": f"Bearer {self.config['api_token']}",
            "Content-Type": "application/json"
        }

        # First, capture the payment if not already captured
        await self._capture_payment(payment_id, headers)

        # Then refund
        payload = {
            "total_amount": {
                "amount": str(amount) if amount else None,
                "currency": "SAR"
            }
        }

        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{self.BASE_URL}/orders/{payment_id}/refund",
                json=payload,
                headers=headers
            )
            data = response.json()

            return {
                "refund_id": data.get("refund_id", payment_id),
                "status": PaymentStatus.REFUNDED,
                "amount": Decimal(data["total_amount"]["amount"])
            }

    async def _capture_payment(self, order_id: str, headers: Dict[str, str]):
        """Capture Tamara payment"""
        async with httpx.AsyncClient() as client:
            await client.post(
                f"{self.BASE_URL}/orders/{order_id}/authorise",
                headers=headers
            )

    async def handle_webhook(
        self,
        payload: Dict[str, Any],
        headers: Dict[str, str]
    ) -> Dict[str, Any]:
        """Handle Tamara webhook"""

        order_id = payload.get("order_id")
        status = payload.get("order_status")

        status_map = {
            "approved": PaymentStatus.SUCCESS,
            "authorised": PaymentStatus.SUCCESS,
            "declined": PaymentStatus.FAILED,
            "expired": PaymentStatus.FAILED
        }

        return {
            "order_id": payload.get("order_reference_id"),
            "status": status_map.get(status, PaymentStatus.PENDING),
            "transaction_id": order_id,
            "amount": Decimal(payload.get("total_amount", {}).get("amount", 0))
        }
