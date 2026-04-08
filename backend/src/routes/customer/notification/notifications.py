# apps/plaza_customer/notification/notifications.py
from fastapi import APIRouter, Depends, status, HTTPException
from schemas.customer.notification.notification import (
    NotificationSuccess,
    NotificationListSuccess,
    NotificationResponse,
    NotificationListResponse,
)
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, update
from models.postgresql.users import Users
from models.postgresql.notifications import Notifications
from core.dependencies import get_current_active_user
from databases_connection.postgres_db import get_db
from datetime import datetime

router = APIRouter()


@router.get('/list', response_model=NotificationListSuccess)
async def list_notifications(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """List user notifications"""
    result = await db.execute(
        select(Notifications)
        .filter(Notifications.user_id == current_user.id)
        .order_by(Notifications.created_at.desc())
    )
    notifications = result.scalars().all()

    notifications_response = [
        NotificationResponse(
            id=n.id,
            user_id=n.user_id,
            type=n.type,
            title=n.title,
            body=n.body,
            data=n.data,  #type: ignore
            is_read=n.is_read,  #type: ignore
            read_at=n.read_at,
            created_at=n.created_at  #type: ignore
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
    db: AsyncSession = Depends(get_db)
):
    """Mark notification as read"""
    result = await db.execute(select(Notifications).filter(
        Notifications.id == notification_id,
        Notifications.user_id == current_user.id
    ))
    notification = result.scalar_one_or_none()

    if not notification:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found"
        )

    notification.is_read = 1 #type: ignore
    notification.read_at = datetime.utcnow()
    await db.commit()
    await db.refresh(notification)

    return NotificationSuccess(
        message="Notification marked as read",
        data=NotificationResponse(
            id=notification.id,
            user_id=notification.user_id,
            type=notification.type,
            title=notification.title,
            body=notification.body,
            data=notification.data, #type: ignore
            is_read=notification.is_read,
            read_at=notification.read_at,
            created_at=notification.created_at #type: ignore
        )
    )


@router.post('/mark-all-read')
async def mark_all_as_read(
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Mark all notifications as read"""
    await db.execute(
        update(Notifications)
        .where(Notifications.user_id == current_user.id, Notifications.is_read == 0)
        .values(is_read=1, read_at=datetime.utcnow())
    )

    await db.commit()

    return {
        "status": "success",
        "message": "All notifications marked as read"
    }


@router.delete('/delete/{notification_id}')
async def delete_notification(
    notification_id: str,
    current_user: Users = Depends(get_current_active_user),
    db: AsyncSession = Depends(get_db)
):
    """Delete notification"""
    result = await db.execute(select(Notifications).filter(
        Notifications.id == notification_id,
        Notifications.user_id == current_user.id
    ))
    notification = result.scalar_one_or_none()

    if not notification:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found"
        )

    await db.delete(notification)
    await db.commit()

    return {
        "status": "success",
        "message": "Notification deleted successfully"
    }
