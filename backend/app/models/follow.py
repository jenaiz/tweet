"""
Follow model (user follows/followers relationship)
"""
from datetime import datetime
from sqlalchemy import Column, DateTime, ForeignKey, Index, UniqueConstraint
from sqlalchemy.dialects.postgresql import UUID

from app.database import Base


class Follow(Base):
    """Follow/Follower relationship"""
    __tablename__ = "follows"
    
    # Foreign keys (composite primary key)
    follower_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), primary_key=True)
    followed_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), primary_key=True)
    
    # Timestamp
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    
    # Indexes for performance
    __table_args__ = (
        Index('ix_follows_follower_id', 'follower_id'),
        Index('ix_follows_followed_id', 'followed_id'),
        # Ensure follower_id != followed_id at DB level (can't follow yourself)
        # Note: This is enforced in application logic instead
    )
