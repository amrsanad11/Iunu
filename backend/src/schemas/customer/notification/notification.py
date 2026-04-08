# schemas/schemas_customer/notification/notification.py
from pydantic import BaseModel
from typing import Optional, List, Literal
from datetime import datetime


class NotificationResponse(BaseModel):
    id: str
    user_id: str
    title: str
    body: str
    type: Optional[str] = None  # order, promotion, system, etc.
    data: Optional[dict] = None
    is_read: int
    read_at: Optional[datetime] = None
    created_at: datetime


class NotificationListResponse(BaseModel):
    notifications: List[NotificationResponse]
    total: int
    unread_count: int


class MarkAsReadRequest(BaseModel):
    notification_ids: List[str]


class NotificationSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: NotificationResponse


class NotificationListSuccess(BaseModel):
    status: Literal["success"] = "success"
    message: str
    data: NotificationListResponse


class NotificationFailed(BaseModel):
    status: Literal["failed"] = "failed"
    message: str
