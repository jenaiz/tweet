"""
Notification model for user notifications system.
"""
from sqlalchemy import Column, Integer, String, Boolean, DateTime, ForeignKey, Enum as SQLEnum
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship
import enum
from app.database import Base


class NotificationType(str, enum.Enum):
    """Types of notifications."""
    LIKE = "like"           # Someone liked your post
    REPLY = "reply"         # Someone replied to your post
    REPOST = "repost"       # Someone reposted your post
    FOLLOW = "follow"       # Someone followed you
    MENTION = "mention"     # Someone mentioned you in a post


class Notification(Base):
    """Notification model for user notifications."""
    __tablename__ = "notifications"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    type = Column(SQLEnum(NotificationType), nullable=False, index=True)
    content = Column(String, nullable=False)  # Description text for the notification
    
    # Related entities (optional, depends on notification type)
    related_post_id = Column(UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=True)
    related_user_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=True)
    
    is_read = Column(Boolean, default=False, nullable=False, index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    # Relationships
    user = relationship("User", foreign_keys=[user_id], backref="notifications")
    related_user = relationship("User", foreign_keys=[related_user_id])
    related_post = relationship("Post", foreign_keys=[related_post_id])

    def __repr__(self):
        return f"<Notification(id={self.id}, type={self.type}, user_id={self.user_id}, is_read={self.is_read})>"
