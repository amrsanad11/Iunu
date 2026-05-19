# core/payment/factory.py
from typing import Dict, Any
from .base import PaymentGateway
from .paymob import PaymobGateway
# from .stripe_gateway import StripeGateway
from .tabby import TabbyGateway
from .tamara import TamaraGateway
from .wallet import WalletGateway
from sqlalchemy.orm import Session 
from sqlalchemy.ext.asyncio import AsyncSession
import os


class PaymentFactory:
    """Factory to create payment gateway instances"""

    @staticmethod
    def create_gateway(gateway_name: str, db: AsyncSession ) -> PaymentGateway:
        """Create payment gateway instance based on name"""

        gateways = {
            "paymob": lambda: PaymobGateway({
                "api_key": os.getenv("PAYMOB_API_KEY"),
                "integration_id": os.getenv("PAYMOB_INTEGRATION_ID"),
                "iframe_id": os.getenv("PAYMOB_IFRAME_ID"),
                "hmac_secret": os.getenv("PAYMOB_HMAC_SECRET")
            }),
            # "stripe": lambda: StripeGateway({
            #     "secret_key": os.getenv("STRIPE_SECRET_KEY"),
            #     "webhook_secret": os.getenv("STRIPE_WEBHOOK_SECRET")
            # }),
            "tabby": lambda: TabbyGateway({
                "secret_key": os.getenv("TABBY_SECRET_KEY"),
                "merchant_code": os.getenv("TABBY_MERCHANT_CODE"),
                "success_url": os.getenv("TABBY_SUCCESS_URL", "https://yourapp.com/payment/success"),
                "cancel_url": os.getenv("TABBY_CANCEL_URL", "https://yourapp.com/payment/cancel"),
                "failure_url": os.getenv("TABBY_FAILURE_URL", "https://yourapp.com/payment/failure")
            }),
            "tamara": lambda: TamaraGateway({
                "api_token": os.getenv("TAMARA_API_TOKEN"),
                "success_url": os.getenv("TAMARA_SUCCESS_URL", "https://yourapp.com/payment/success"),
                "cancel_url": os.getenv("TAMARA_CANCEL_URL", "https://yourapp.com/payment/cancel"),
                "failure_url": os.getenv("TAMARA_FAILURE_URL", "https://yourapp.com/payment/failure"),
                "webhook_url": os.getenv("TAMARA_WEBHOOK_URL", "https://yourapp.com/webhooks/tamara")
            }),
            "wallet": lambda: WalletGateway({}, db) if db else None
        }

        gateway_factory = gateways.get(gateway_name.lower())
        if not gateway_factory:
            raise ValueError(f"Unknown payment gateway: {gateway_name}")

        gateway = gateway_factory()
        if gateway is None:
            raise ValueError(f"Failed to create gateway: {gateway_name}")

        return gateway
