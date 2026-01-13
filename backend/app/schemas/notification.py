"""
Schemas for notifications.
"""
from pydantic import BaseModel
from datetime import datetime
from typing import Optional
from uuid import UUID


class NotificationResponse(BaseModel):
    """Notification response schema."""
    id: int
    user_id: UUID
    type: str
    content: str
    related_post_id: Optional[UUID]
    related_user_id: Optional[UUID]
    is_read: bool
    created_at: datetime
    
    # Additional info about related entities
    related_user_username: Optional[str] = None
    related_user_display_name: Optional[str] = None
    related_user_avatar_url: Optional[str] = None
    
    class Config:
        from_attributes = True


class NotificationUpdate(BaseModel):
    """Schema to mark notification as read."""
    is_read: bool


class NotificationStats(BaseModel):
    """Statistics about user notifications."""
    total: int
    unread: int
