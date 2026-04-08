# core/payment/tabby.py
import httpx
from typing import Dict, Any, Optional
from decimal import Decimal
from .base import PaymentGateway, PaymentStatus


class TabbyGateway(PaymentGateway):
    """Tabby Buy Now Pay Later for MENA region"""

    BASE_URL = "https://api.tabby.ai/api/v2"

    async def create_payment(
        self,
        order_id: str,
        amount: Decimal,
        currency: str,
        customer_info: Dict[str, Any],
        metadata: Optional[Dict[str, Any]] = None
    ) -> Dict[str, Any]:
        """Create Tabby payment session"""

        headers = {
            "Authorization": f"Bearer {self.config['secret_key']}",
            "Content-Type": "application/json"
        }

        payload = {
            "payment": {
                "amount": str(amount),
                "currency": currency,
                "description": f"Order #{order_id}",
                "buyer": {
                    "phone": customer_info.get("phone"),
                    "email": customer_info.get("email"),
                    "name": customer_info.get("name")
                },
                "order": {
                    "reference_id": order_id,
                    "items": metadata.get("items", []) if metadata else []
                },
                "buyer_history": {
                    "registered_since": customer_info.get("registered_since"),
                    "loyalty_level": 0
                }
            },
            "lang": "en",
            "merchant_code": self.config["merchant_code"],
            "merchant_urls": {
                "success": self.config["success_url"],
                "cancel": self.config["cancel_url"],
                "failure": self.config["failure_url"]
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
                "payment_id": data["payment"]["id"],
                "payment_url": data["configuration"]["available_products"]["installments"][0]["web_url"],
                "status": PaymentStatus.PENDING,
                "gateway": "tabby"
            }

    async def verify_payment(
        self,
        payment_id: str,
        transaction_id: Optional[str] = None
    ) -> Dict[str, Any]:
        """Verify Tabby payment"""

        headers = {
            "Authorization": f"Bearer {self.config['secret_key']}"
        }

        async with httpx.AsyncClient() as client:
            response = await client.get(
                f"{self.BASE_URL}/payments/{payment_id}",
                headers=headers
            )
            data = response.json()

            status_map = {
                "AUTHORIZED": PaymentStatus.SUCCESS,
                "CLOSED": PaymentStatus.SUCCESS,
                "REJECTED": PaymentStatus.FAILED,
                "EXPIRED": PaymentStatus.FAILED,
                "CREATED": PaymentStatus.PENDING
            }

            return {
                "status": status_map.get(data["status"], PaymentStatus.PENDING),
                "amount": Decimal(data["amount"]),
                "transaction_id": payment_id,
                "gateway_response": data
            }

    async def refund_payment(
        self,
        payment_id: str,
        amount: Optional[Decimal] = None
    ) -> Dict[str, Any]:
        """Refund Tabby payment"""

        headers = {
            "Authorization": f"Bearer {self.config['secret_key']}",
            "Content-Type": "application/json"
        }

        payload = {
            "amount": str(amount) if amount else None
        }

        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{self.BASE_URL}/payments/{payment_id}/refunds",
                json=payload,
                headers=headers
            )
            data = response.json()

            return {
                "refund_id": data["id"],
                "status": PaymentStatus.REFUNDED,
                "amount": Decimal(data["amount"])
            }

    async def handle_webhook(
        self,
        payload: Dict[str, Any],
        headers: Dict[str, str]
    ) -> Dict[str, Any]:
        """Handle Tabby webhook"""

        # Tabby sends webhook for payment status changes
        payment_id = payload.get("id")
        status = payload.get("status")

        status_map = {
            "AUTHORIZED": PaymentStatus.SUCCESS,
            "CLOSED": PaymentStatus.SUCCESS,
            "REJECTED": PaymentStatus.FAILED,
            "EXPIRED": PaymentStatus.FAILED
        }

        return {
            "order_id": payload.get("order", {}).get("reference_id"),
            "status": status_map.get(status, PaymentStatus.PENDING),
            "transaction_id": payment_id,
            "amount": Decimal(payload.get("amount", 0))
        }
