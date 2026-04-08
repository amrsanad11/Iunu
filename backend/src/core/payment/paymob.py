# core/payment/paymob.py
import httpx
from typing import Dict, Any, Optional
from decimal import Decimal
from .base import PaymentGateway, PaymentStatus
import hashlib


class PaymobGateway(PaymentGateway):
    """Paymob payment gateway for Egypt"""

    BASE_URL = "https://accept.paymob.com/api"

    async def create_payment(
        self,
        order_id: str,
        amount: Decimal,
        currency: str,
        customer_info: Dict[str, Any],
        metadata: Optional[Dict[str, Any]] = None
    ) -> Dict[str, Any]:
        """Create Paymob payment"""

        # Step 1: Get auth token
        auth_token = await self._get_auth_token()

        # Step 2: Register order
        paymob_order = await self._register_order(
            auth_token,
            order_id,
            amount,
            currency
        )

        # Step 3: Get payment key
        payment_key = await self._get_payment_key(
            auth_token,
            paymob_order["id"],
            amount,
            currency,
            customer_info
        )

        # Step 4: Generate payment URL
        payment_url = f"https://accept.paymob.com/api/acceptance/iframes/{self.config['iframe_id']}?payment_token={payment_key}"

        return {
            "payment_id": str(paymob_order["id"]),
            "payment_url": payment_url,
            "status": PaymentStatus.PENDING,
            "gateway": "paymob"
        }

    async def _get_auth_token(self) -> str:
        """Get Paymob authentication token"""
        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{self.BASE_URL}/auth/tokens",
                json={"api_key": self.config["api_key"]}
            )
            data = response.json()
            return data["token"]

    async def _register_order(
        self,
        auth_token: str,
        order_id: str,
        amount: Decimal,
        currency: str
    ) -> Dict[str, Any]:
        """Register order with Paymob"""
        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{self.BASE_URL}/ecommerce/orders",
                json={
                    "auth_token": auth_token,
                    "delivery_needed": "false",
                    "amount_cents": int(amount * 100),
                    "currency": currency,
                    "merchant_order_id": order_id
                }
            )
            return response.json()

    async def _get_payment_key(
        self,
        auth_token: str,
        order_id: int,
        amount: Decimal,
        currency: str,
        customer_info: Dict[str, Any]
    ) -> str:
        """Get payment key for iframe"""
        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{self.BASE_URL}/acceptance/payment_keys",
                json={
                    "auth_token": auth_token,
                    "amount_cents": int(amount * 100),
                    "expiration": 3600,
                    "order_id": order_id,
                    "billing_data": {
                        "email": customer_info.get("email", "NA"),
                        "first_name": customer_info.get("first_name", "NA"),
                        "last_name": customer_info.get("last_name", "NA"),
                        "phone_number": customer_info.get("phone", "NA"),
                        "country": "EG",
                        "city": "NA",
                        "street": "NA",
                        "building": "NA",
                        "floor": "NA",
                        "apartment": "NA"
                    },
                    "currency": currency,
                    "integration_id": self.config["integration_id"]
                }
            )
            data = response.json()
            return data["token"]

    async def verify_payment(
        self,
        payment_id: str,
        transaction_id: Optional[str] = None
    ) -> Dict[str, Any]:
        """Verify Paymob payment"""
        auth_token = await self._get_auth_token()

        async with httpx.AsyncClient() as client:
            response = await client.get(
                f"{self.BASE_URL}/acceptance/transactions/{transaction_id}",
                params={"token": auth_token}
            )
            data = response.json()

            return {
                "status": PaymentStatus.SUCCESS if data["success"] else PaymentStatus.FAILED,
                "amount": Decimal(str(data["amount_cents"])) / 100,
                "transaction_id": str(data["id"]),
                "gateway_response": data
            }

    async def refund_payment(
        self,
        payment_id: str,
        amount: Optional[Decimal] = None
    ) -> Dict[str, Any]:
        """Refund Paymob payment"""
        auth_token = await self._get_auth_token()

        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{self.BASE_URL}/acceptance/void_refund/refund",
                json={
                    "auth_token": auth_token,
                    "transaction_id": payment_id,
                    "amount_cents": int(amount * 100) if amount else None
                }
            )
            data = response.json()

            return {
                "refund_id": str(data["id"]),
                "status": PaymentStatus.REFUNDED,
                "amount": Decimal(str(data["amount_cents"])) / 100
            }

    async def handle_webhook(
        self,
        payload: Dict[str, Any],
        headers: Dict[str, str]
    ) -> Dict[str, Any]:
        """Handle Paymob webhook"""
        # Verify HMAC
        if not self._verify_hmac(payload):
            raise ValueError("Invalid HMAC signature")

        obj = payload.get("obj", {})

        return {
            "order_id": obj.get("merchant_order_id"),
            "status": PaymentStatus.SUCCESS if obj.get("success") else PaymentStatus.FAILED,
            "transaction_id": str(obj.get("id")),
            "amount": Decimal(str(obj.get("amount_cents", 0))) / 100
        }

    def _verify_hmac(self, payload: Dict[str, Any]) -> bool:
        """Verify Paymob HMAC signature"""
        obj = payload.get("obj", {})

        # Concatenate values in specific order
        concat_string = (
            f"{obj.get('amount_cents')}"
            f"{obj.get('created_at')}"
            f"{obj.get('currency')}"
            f"{obj.get('error_occured')}"
            f"{obj.get('has_parent_transaction')}"
            f"{obj.get('id')}"
            f"{obj.get('integration_id')}"
            f"{obj.get('is_3d_secure')}"
            f"{obj.get('is_auth')}"
            f"{obj.get('is_capture')}"
            f"{obj.get('is_refunded')}"
            f"{obj.get('is_standalone_payment')}"
            f"{obj.get('is_voided')}"
            f"{obj.get('order')}"
            f"{obj.get('owner')}"
            f"{obj.get('pending')}"
            f"{obj.get('source_data_pan')}"
            f"{obj.get('source_data_sub_type')}"
            f"{obj.get('source_data_type')}"
            f"{obj.get('success')}"
        )

        calculated_hmac = hashlib.sha512(
            (concat_string + self.config["hmac_secret"]).encode()
        ).hexdigest()

        return calculated_hmac == payload.get("hmac")
