"""
Like model
"""
from sqlalchemy import Column, String, DateTime, ForeignKey, Index
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.sql import func
import uuid

from app.database import Base


class Like(Base):
    """Like model for post likes"""
    __tablename__ = "likes"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    post_id = Column(UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), nullable=False)

    # Add composite index for user_id and post_id (unique constraint)
    __table_args__ = (
        Index('idx_likes_user_post', 'user_id', 'post_id', unique=True),
        Index('idx_likes_post_id', 'post_id'),
        Index('idx_likes_user_id', 'user_id'),
    )
