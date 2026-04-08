# # core/payment/stripe_gateway.py
# import stripe
# from typing import Dict, Any, Optional
# from decimal import Decimal
# from .base import PaymentGateway, PaymentStatus


# class StripeGateway(PaymentGateway):
#     """Stripe payment gateway for international cards"""

#     def __init__(self, config: Dict[str, Any]):
#         super().__init__(config)
#         stripe.api_key = config["secret_key"]

#     async def create_payment(
#         self,
#         order_id: str,
#         amount: Decimal,
#         currency: str,
#         customer_info: Dict[str, Any],
#         metadata: Optional[Dict[str, Any]] = None
#     ) -> Dict[str, Any]:
#         """Create Stripe payment intent"""

#         # Create payment intent
#         intent = stripe.PaymentIntent.create(
#             amount=int(amount * 100),  # Convert to cents
#             currency=currency.lower(),
#             metadata={
#                 "order_id": order_id,
#                 **(metadata or {})
#             },
#             description=f"Order #{order_id}",
#             receipt_email=customer_info.get("email")
#         )

#         return {
#             "payment_id": intent.id,
#             "payment_url": intent.client_secret,  # Used for Stripe.js
#             "status": PaymentStatus.PENDING,
#             "gateway": "stripe",
#             "client_secret": intent.client_secret
#         }

#     async def verify_payment(
#         self,
#         payment_id: str,
#         transaction_id: Optional[str] = None
#     ) -> Dict[str, Any]:
#         """Verify Stripe payment"""

#         intent = stripe.PaymentIntent.retrieve(payment_id)

#         status_map = {
#             "succeeded": PaymentStatus.SUCCESS,
#             "processing": PaymentStatus.PENDING,
#             "requires_payment_method": PaymentStatus.FAILED,
#             "requires_confirmation": PaymentStatus.PENDING,
#             "requires_action": PaymentStatus.PENDING,
#             "canceled": PaymentStatus.CANCELLED,
#         }

#         return {
#             "status": status_map.get(intent.status, PaymentStatus.FAILED),
#             "amount": Decimal(str(intent.amount)) / 100,
#             "transaction_id": intent.id,
#             "gateway_response": intent
#         }

#     async def refund_payment(
#         self,
#         payment_id: str,
#         amount: Optional[Decimal] = None
#     ) -> Dict[str, Any]:
#         """Refund Stripe payment"""

#         refund_params = {"payment_intent": payment_id}
#         if amount:
#             refund_params["amount"] = int(amount * 100)

#         refund = stripe.Refund.create(**refund_params)

#         return {
#             "refund_id": refund.id,
#             "status": PaymentStatus.REFUNDED if refund.status == "succeeded" else PaymentStatus.PENDING,
#             "amount": Decimal(str(refund.amount)) / 100
#         }

#     async def handle_webhook(
#         self,
#         payload: Dict[str, Any],
#         headers: Dict[str, str]
#     ) -> Dict[str, Any]:
#         """Handle Stripe webhook"""

#         # Verify webhook signature
#         sig_header = headers.get("stripe-signature")
#         endpoint_secret = self.config.get("webhook_secret")

#         try:
#             event = stripe.Webhook.construct_event(
#                 payload, sig_header, endpoint_secret
#             )
#         except ValueError:
#             raise ValueError("Invalid payload")
#         except stripe.error.SignatureVerificationError:
#             raise ValueError("Invalid signature")

#         # Handle event
#         if event.type == "payment_intent.succeeded":
#             intent = event.data.object
#             return {
#                 "order_id": intent.metadata.get("order_id"),
#                 "status": PaymentStatus.SUCCESS,
#                 "transaction_id": intent.id,
#                 "amount": Decimal(str(intent.amount)) / 100
#             }
#         elif event.type == "payment_intent.payment_failed":
#             intent = event.data.object
#             return {
#                 "order_id": intent.metadata.get("order_id"),
#                 "status": PaymentStatus.FAILED,
#                 "transaction_id": intent.id,
#                 "amount": Decimal(str(intent.amount)) / 100
#             }

#         return {"status": "ignored"}
