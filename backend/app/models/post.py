"""
Post model (Tweet)
"""
import uuid
from datetime import datetime
from sqlalchemy import Column, String, Text, Integer, Boolean, DateTime, ForeignKey, Index
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship

from app.database import Base


class Post(Base):
    """Post (Tweet) model"""
    __tablename__ = "posts"
    
    # Primary key
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    
    # Foreign keys
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    reply_to_id = Column(UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=True)
    repost_of_id = Column(UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=True)
    
    # Content
    content = Column(Text, nullable=False)
    
    # Media attachments (stored as JSON array of URLs)
    media_urls = Column(Text, nullable=True)  # JSON array as string
    
    # Engagement counters (denormalized for performance)
    likes_count = Column(Integer, default=0, nullable=False)
    reposts_count = Column(Integer, default=0, nullable=False)
    replies_count = Column(Integer, default=0, nullable=False)
    views_count = Column(Integer, default=0, nullable=False)
    
    # Flags
    is_deleted = Column(Boolean, default=False, nullable=False)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow, nullable=False)
    
    # Relationships
    author = relationship("User", foreign_keys=[user_id], backref="posts")
    reply_to = relationship("Post", remote_side=[id], foreign_keys=[reply_to_id], backref="replies")
    repost_of = relationship("Post", remote_side=[id], foreign_keys=[repost_of_id], backref="reposts")
    
    # Indexes for performance
    __table_args__ = (
        Index('ix_posts_user_id', 'user_id'),
        Index('ix_posts_created_at', 'created_at'),
        Index('ix_posts_reply_to_id', 'reply_to_id'),
        Index('ix_posts_repost_of_id', 'repost_of_id'),
    )
