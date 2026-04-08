# apps/plaza_customer/notification/notifications.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.schemas_customer.notification.notification import (
    NotificationSuccess,
    NotificationListSuccess,
    NotificationResponse,
    NotificationListResponse,
)
from sqlalchemy.orm import Session
from models.user import Users
from models.notifications import Notifications
from core.dependencies import get_current_active_user
from database import get_db
from datetime import datetime

router = APIRouter()


@router.get('/list', response_model=NotificationListSuccess)
async def list_notifications(
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """List user notifications"""
    notifications = db.query(Notifications).filter(
        Notifications.user_id == current_user.id
    ).order_by(Notifications.created_at.desc()).all()

    notifications_response = [
        NotificationResponse(
            id=n.id,
            user_id=n.user_id,
            type=n.type,
            title=n.title,
            message=n.message,
            data=n.data,
            is_read=n.is_read,
            read_at=n.read_at,
            created_at=n.created_at
        ) for n in notifications
    ]

    unread_count = sum(1 for n in notifications if not n.is_read)

    return NotificationListSuccess(
        message="Notifications retrieved successfully",
        data=NotificationListResponse(
            notifications=notifications_response,
            total=len(notifications_response),
            unread_count=unread_count
        )
    )


@router.post('/read/{notification_id}', response_model=NotificationSuccess)
async def mark_as_read(
    notification_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Mark notification as read"""
    notification = db.query(Notifications).filter(
        Notifications.id == notification_id,
        Notifications.user_id == current_user.id
    ).first()

    if not notification:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found"
        )

    notification.is_read = 1
    notification.read_at = datetime.utcnow()
    db.commit()
    db.refresh(notification)

    return NotificationSuccess(
        message="Notification marked as read",
        data=NotificationResponse(
            id=notification.id,
            user_id=notification.user_id,
            type=notification.type,
            title=notification.title,
            message=notification.message,
            data=notification.data,
            is_read=notification.is_read,
            read_at=notification.read_at,
            created_at=notification.created_at
        )
    )


@router.post('/mark-all-read')
async def mark_all_as_read(
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Mark all notifications as read"""
    db.query(Notifications).filter(
        Notifications.user_id == current_user.id,
        Notifications.is_read == 0
    ).update({
        "is_read": 1,
        "read_at": datetime.utcnow()
    })

    db.commit()

    return {
        "status": "success",
        "message": "All notifications marked as read"
    }


@router.delete('/delete/{notification_id}')
async def delete_notification(
    notification_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Delete notification"""
    notification = db.query(Notifications).filter(
        Notifications.id == notification_id,
        Notifications.user_id == current_user.id
    ).first()

    if not notification:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found"
        )

    db.delete(notification)
    db.commit()

    return {
        "status": "success",
        "message": "Notification deleted successfully"
    }
