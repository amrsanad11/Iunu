import firebase_admin
from firebase_admin import credentials, messaging

# ----------------------------------------------------------------------
# Init Firebase once (safe to reuse across multiple apps)
# ----------------------------------------------------------------------
def init_firebase():
    """
    Initialize Firebase if not already initialized.
    """
    if not firebase_admin._apps:
        cred = credentials.Certificate("firebase_key.json")
        firebase_admin.initialize_app(cred)


# ----------------------------------------------------------------------
# Send Notification to a Single Device by FCM Token
# ----------------------------------------------------------------------
def send_push_notification(token: str, title: str, body: str, data: dict = None):
    """
    Sends push notification to a device via FCM token.
    
    token: FCM registration token
    title: Notification title
    body: Notification message
    data: Optional custom data payload (dict)
    """
    init_firebase()

    message = messaging.Message(
        notification=messaging.Notification(title=title, body=body),
        data=data if data else {},
        token=token,
    )

    try:
        response = messaging.send(message)
        return {"status": "success", "message_id": response}
    except Exception as e:
        return {"status": "error", "error": str(e)}


# ----------------------------------------------------------------------
# Send Notification to Multiple Devices
# ----------------------------------------------------------------------
def send_push_notification_to_many(tokens: list, title: str, body: str, data: dict = None):
    """
    Sends notification to multiple devices (batch send).
    """
    init_firebase()

    message = messaging.MulticastMessage(
        notification=messaging.Notification(title=title, body=body),
        data=data if data else {},
        tokens=tokens,
    )

    response = messaging.send_multicast(message)

    return {
        "success_count": response.success_count,
        "failure_count": response.failure_count,
        "responses": [r.__dict__ for r in response.responses]
    }


# ----------------------------------------------------------------------
# Send Notification to Topic (Group Broadcast)
# ----------------------------------------------------------------------
def send_push_notification_to_topic(topic_name: str, title: str, body: str, data: dict = None):
    """
    Sends notification to all subscribers of a topic.
    Example: send to all drivers, all users, all admins.
    """
    init_firebase()

    message = messaging.Message(
        notification=messaging.Notification(title=title, body=body),
        data=data if data else {},
        topic=topic_name,
    )

    try:
        response = messaging.send(message)
        return {"status": "success", "message_id": response}

    except Exception as e:
        return {"status": "error", "error": str(e)}


# ----------------------------------------------------------------------
# Subscribe Devices to Topic
# ----------------------------------------------------------------------
def subscribe_tokens_to_topic(tokens: list, topic_name: str):
    """
    Subscribe multiple FCM tokens to a topic.
    """
    init_firebase()
    return messaging.subscribe_to_topic(tokens, topic_name)


# ----------------------------------------------------------------------
# Unsubscribe Devices from Topic
# ----------------------------------------------------------------------
def unsubscribe_tokens_from_topic(tokens: list, topic_name: str):
    """
    Unsubscribe tokens from topic.
    """
    init_firebase()
    return messaging.unsubscribe_from_topic(tokens, topic_name)
