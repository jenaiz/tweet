"""
Service for managing notifications.
"""
from sqlalchemy.orm import Session, joinedload
from typing import List, Optional
from uuid import UUID

from app.models import Notification, NotificationType, User
from app.schemas.notification import NotificationResponse


def create_notification(
    db: Session,
    user_id: UUID,
    notification_type: NotificationType,
    content: str,
    related_post_id: Optional[UUID] = None,
    related_user_id: Optional[UUID] = None
) -> Notification:
    """Create a new notification."""
    notification = Notification(
        user_id=user_id,
        type=notification_type,
        content=content,
        related_post_id=related_post_id,
        related_user_id=related_user_id
    )
    db.add(notification)
    db.flush()  # Flush instead of commit - let caller handle transaction
    return notification


def get_user_notifications(
    db: Session,
    user_id: UUID,
    skip: int = 0,
    limit: int = 50,
    unread_only: bool = False
) -> List[NotificationResponse]:
    """Get notifications for a user."""
    query = db.query(Notification).options(
        joinedload(Notification.related_user).joinedload(User.profile)
    ).filter(Notification.user_id == user_id)
    
    if unread_only:
        query = query.filter(Notification.is_read == False)
    
    notifications = query.order_by(
        Notification.created_at.desc()
    ).offset(skip).limit(limit).all()
    
    # Build response with related user info
    results = []
    for notif in notifications:
        result = NotificationResponse.from_orm(notif)
        if notif.related_user:
            result.related_user_username = notif.related_user.username
            result.related_user_avatar_url = notif.related_user.avatar_url
            if notif.related_user.profile:
                result.related_user_display_name = notif.related_user.profile.display_name
        results.append(result)
    
    return results


def mark_as_read(db: Session, notification_id: int, user_id: UUID) -> Optional[Notification]:
    """Mark a notification as read."""
    notification = db.query(Notification).filter(
        Notification.id == notification_id,
        Notification.user_id == user_id
    ).first()
    
    if notification:
        notification.is_read = True
        db.commit()
        db.refresh(notification)
    
    return notification


def mark_all_as_read(db: Session, user_id: UUID) -> int:
    """Mark all notifications as read for a user."""
    count = db.query(Notification).filter(
        Notification.user_id == user_id,
        Notification.is_read == False
    ).update({"is_read": True})
    db.commit()
    return count


def get_unread_count(db: Session, user_id: UUID) -> int:
    """Get count of unread notifications."""
    return db.query(Notification).filter(
        Notification.user_id == user_id,
        Notification.is_read == False
    ).count()


def delete_notification(db: Session, notification_id: int, user_id: UUID) -> bool:
    """Delete a notification."""
    notification = db.query(Notification).filter(
        Notification.id == notification_id,
        Notification.user_id == user_id
    ).first()
    
    if notification:
        db.delete(notification)
        db.commit()
        return True
    return False
