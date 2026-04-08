# core/fcm.py
"""
Firebase Cloud Messaging (FCM) integration for push notifications
"""
import firebase_admin
from firebase_admin import credentials, messaging
import os
from typing import List, Dict, Optional
from database import settings


# Initialize Firebase Admin SDK
def initialize_firebase():
    """Initialize Firebase Admin SDK with credentials"""
    try:
        cred_path = os.path.join(
            os.path.dirname(__file__),
            "..",
            settings.FIREBASE_CREDENTIALS_PATH if hasattr(
                settings, 'FIREBASE_CREDENTIALS_PATH') else "plaza-e29de-firebase-adminsdk-fbsvc-7395c3f492.json"
        )

        if not os.path.exists(cred_path):
            print(f"⚠️ Firebase credentials file not found at: {cred_path}")
            return False

        cred = credentials.Certificate(cred_path)
        firebase_admin.initialize_app(cred)
        print("✅ Firebase Admin SDK initialized successfully")
        return True
    except Exception as e:
        print(f"❌ Firebase initialization failed: {e}")
        return False


def send_notification(
    token: str,
    title: str,
    body: str,
    data: Optional[Dict[str, str]] = None,
    image_url: Optional[str] = None
) -> bool:
    """
    Send push notification to a single device

    Args:
        token: FCM device token
        title: Notification title
        body: Notification body
        data: Optional custom data payload
        image_url: Optional image URL for rich notification

    Returns:
        bool: True if sent successfully
    """
    try:
        notification = messaging.Notification(
            title=title,
            body=body,
            image=image_url
        )

        message = messaging.Message(
            notification=notification,
            data=data or {},
            token=token
        )

        response = messaging.send(message)
        print(f"✅ Notification sent successfully: {response}")
        return True

    except Exception as e:
        print(f"❌ Failed to send notification: {e}")
        return False


def send_multicast_notification(
    tokens: List[str],
    title: str,
    body: str,
    data: Optional[Dict[str, str]] = None,
    image_url: Optional[str] = None
) -> Dict[str, int]:
    """
    Send push notification to multiple devices

    Args:
        tokens: List of FCM device tokens
        title: Notification title
        body: Notification body
        data: Optional custom data payload
        image_url: Optional image URL

    Returns:
        dict: Success and failure counts
    """
    try:
        notification = messaging.Notification(
            title=title,
            body=body,
            image=image_url
        )

        message = messaging.MulticastMessage(
            notification=notification,
            data=data or {},
            tokens=tokens
        )

        response = messaging.send_multicast(message)

        result = {
            "success_count": response.success_count,
            "failure_count": response.failure_count
        }

        print(
            f"✅ Multicast sent - Success: {result['success_count']}, Failed: {result['failure_count']}")
        return result

    except Exception as e:
        print(f"❌ Failed to send multicast: {e}")
        return {"success_count": 0, "failure_count": len(tokens)}


def send_topic_notification(
    topic: str,
    title: str,
    body: str,
    data: Optional[Dict[str, str]] = None,
    image_url: Optional[str] = None
) -> bool:
    """
    Send push notification to a topic (all subscribed devices)

    Args:
        topic: Topic name (e.g., 'all_users', 'promotions')
        title: Notification title
        body: Notification body
        data: Optional custom data payload
        image_url: Optional image URL

    Returns:
        bool: True if sent successfully
    """
    try:
        notification = messaging.Notification(
            title=title,
            body=body,
            image=image_url
        )

        message = messaging.Message(
            notification=notification,
            data=data or {},
            topic=topic
        )

        response = messaging.send(message)
        print(f"✅ Topic notification sent successfully: {response}")
        return True

    except Exception as e:
        print(f"❌ Failed to send topic notification: {e}")
        return False


def subscribe_to_topic(tokens: List[str], topic: str) -> Dict[str, int]:
    """
    Subscribe devices to a topic

    Args:
        tokens: List of FCM device tokens
        topic: Topic name

    Returns:
        dict: Success and failure counts
    """
    try:
        response = messaging.subscribe_to_topic(tokens, topic)

        result = {
            "success_count": response.success_count,
            "failure_count": response.failure_count
        }

        print(
            f"✅ Subscribed to topic '{topic}' - Success: {result['success_count']}, Failed: {result['failure_count']}")
        return result

    except Exception as e:
        print(f"❌ Failed to subscribe to topic: {e}")
        return {"success_count": 0, "failure_count": len(tokens)}


def unsubscribe_from_topic(tokens: List[str], topic: str) -> Dict[str, int]:
    """
    Unsubscribe devices from a topic

    Args:
        tokens: List of FCM device tokens
        topic: Topic name

    Returns:
        dict: Success and failure counts
    """
    try:
        response = messaging.unsubscribe_from_topic(tokens, topic)

        result = {
            "success_count": response.success_count,
            "failure_count": response.failure_count
        }

        print(
            f"✅ Unsubscribed from topic '{topic}' - Success: {result['success_count']}, Failed: {result['failure_count']}")
        return result

    except Exception as e:
        print(f"❌ Failed to unsubscribe from topic: {e}")
        return {"success_count": 0, "failure_count": len(tokens)}


# Notification templates for common use cases
class NotificationTemplates:
    """Pre-defined notification templates"""

    @staticmethod
    def order_confirmed(order_number: str) -> Dict[str, str]:
        return {
            "title": "Order Confirmed! 🎉",
            "body": f"Your order #{order_number} has been confirmed and is being processed.",
            "data": {"type": "order", "order_number": order_number}
        }

    @staticmethod
    def order_shipped(order_number: str, tracking_number: str) -> Dict[str, str]:
        return {
            "title": "Order Shipped! 📦",
            "body": f"Your order #{order_number} is on its way! Track: {tracking_number}",
            "data": {"type": "order", "order_number": order_number, "tracking": tracking_number}
        }

    @staticmethod
    def order_delivered(order_number: str) -> Dict[str, str]:
        return {
            "title": "Order Delivered! ✅",
            "body": f"Your order #{order_number} has been delivered. Enjoy your purchase!",
            "data": {"type": "order", "order_number": order_number}
        }

    @staticmethod
    def order_cancelled(order_number: str) -> Dict[str, str]:
        return {
            "title": "Order Cancelled",
            "body": f"Your order #{order_number} has been cancelled.",
            "data": {"type": "order", "order_number": order_number}
        }

    @staticmethod
    def payment_success(order_number: str, amount: str) -> Dict[str, str]:
        return {
            "title": "Payment Successful! 💳",
            "body": f"Payment of {amount} for order #{order_number} was successful.",
            "data": {"type": "payment", "order_number": order_number}
        }

    @staticmethod
    def promotion(title: str, message: str, image_url: Optional[str] = None) -> Dict[str, str]:
        return {
            "title": title,
            "body": message,
            "image_url": image_url,
            "data": {"type": "promotion"}
        }

    @staticmethod
    def new_message(sender: str, preview: str) -> Dict[str, str]:
        return {
            "title": f"New message from {sender}",
            "body": preview,
            "data": {"type": "message", "sender": sender}
        }
