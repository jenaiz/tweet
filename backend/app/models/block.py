"""
Block model - User blocking functionality
"""
from datetime import datetime
from sqlalchemy import Column, DateTime, ForeignKey, UniqueConstraint
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
import uuid

from app.database import Base


class Block(Base):
    """Block model - represents a user blocking another user"""
    
    __tablename__ = "blocks"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    blocker_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    blocked_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    
    # Relationships
    blocker = relationship("User", foreign_keys=[blocker_id], backref="blocks_given")
    blocked = relationship("User", foreign_keys=[blocked_id], backref="blocks_received")
    
    # Constraints
    __table_args__ = (
        UniqueConstraint('blocker_id', 'blocked_id', name='unique_block'),
    )
    
    def __repr__(self):
        return f"<Block(blocker_id={self.blocker_id}, blocked_id={self.blocked_id})>"
